package rs.antonijevic.rig_master

import android.Manifest
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import kotlin.math.abs
import kotlin.math.min
import kotlin.math.sqrt

class MainActivity : FlutterActivity() {
    private val audioExecutor = Executors.newCachedThreadPool()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var activeToneTrack: AudioTrack? = null
    private var pitchEventSink: EventChannel.EventSink? = null
    @Volatile
    private var isListeningPitch = false
    private var pendingPermResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        EventChannel(messenger, "rs.antonijevic.rig_master/pitch_stream").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    pitchEventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    pitchEventSink = null
                    stopPitchDetection()
                }
            }
        )

        MethodChannel(messenger, "rs.antonijevic.rig_master/studio_audio").setMethodCallHandler { call, result ->
            when (call.method) {
                "playWav" -> {
                    val wavBytes = call.argument<ByteArray>("wav")
                    val isTone = call.argument<Boolean>("isTone") ?: false
                    if (wavBytes == null || wavBytes.size <= 44) {
                        result.success(false)
                    } else {
                        playWavBytes(wavBytes, isTone)
                        result.success(true)
                    }
                }
                "stopTone" -> {
                    stopActiveTone()
                    result.success(true)
                }
                "startPitchDetection" -> {
                    if (ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO)
                        == PackageManager.PERMISSION_GRANTED
                    ) {
                        val ok = startAudioRecordLoop()
                        result.success(ok)
                    } else {
                        pendingPermResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.RECORD_AUDIO),
                            9011
                        )
                    }
                }
                "stopPitchDetection" -> {
                    stopPitchDetection()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 9011) {
            val res = pendingPermResult
            pendingPermResult = null
            if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                val ok = startAudioRecordLoop()
                res?.success(ok)
            } else {
                res?.success(false)
            }
        }
    }

    private fun stopActiveTone() {
        try {
            activeToneTrack?.pause()
            activeToneTrack?.flush()
            activeToneTrack?.release()
        } catch (_: Exception) {
        }
        activeToneTrack = null
    }

    private fun playWavBytes(wavBytes: ByteArray, isTone: Boolean) {
        if (isTone) {
            stopActiveTone()
        }
        audioExecutor.execute {
            try {
                // Skip 44-byte standard WAV header
                val pcmLength = wavBytes.size - 44
                if (pcmLength <= 0) return@execute
                val track = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_MEDIA)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build()
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(44100)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build()
                    )
                    .setBufferSizeInBytes(pcmLength.coerceAtLeast(2048))
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .build()

                track.write(wavBytes, 44, pcmLength)
                track.setVolume(AudioTrack.getMaxVolume())
                if (isTone) {
                    activeToneTrack = track
                }
                track.play()
                if (!isTone) {
                    val durationMs = (pcmLength.toLong() * 1000L) / (44100L * 2L) + 80L
                    Thread.sleep(durationMs)
                    track.release()
                }
            } catch (_: Exception) {
            }
        }
    }

    private fun startAudioRecordLoop(): Boolean {
        stopPitchDetection()
        val sampleRate = 44100
        val minBuf = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        if (minBuf <= 0) return false
        val bufferSize = maxOf(minBuf, 4096 * 2)

        return try {
            val recorder = AudioRecord(
                MediaRecorder.AudioSource.MIC,
                sampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                bufferSize
            )
            if (recorder.state != AudioRecord.STATE_INITIALIZED) {
                recorder.release()
                return false
            }
            recorder.startRecording()
            isListeningPitch = true

            audioExecutor.execute {
                val shortBuf = ShortArray(4096)
                val floatBuf = FloatArray(4096)
                try {
                    while (isListeningPitch) {
                        val read = recorder.read(shortBuf, 0, shortBuf.size)
                        if (read >= 1024) {
                            var sumSq = 0.0
                            for (i in 0 until read) {
                                val f = shortBuf[i] / 32768.0f
                                floatBuf[i] = f
                                sumSq += f * f
                            }
                            val rms = sqrt(sumSq / read)
                            val freq = if (rms >= 0.006) {
                                detectFundamentalFrequency(floatBuf, read, sampleRate.toDouble())
                            } else {
                                0.0
                            }
                            mainHandler.post {
                                pitchEventSink?.success(
                                    mapOf("frequency" to freq, "rms" to rms)
                                )
                            }
                        }
                    }
                } catch (_: Exception) {
                } finally {
                    try {
                        recorder.stop()
                    } catch (_: Exception) {
                    }
                    recorder.release()
                }
            }
            true
        } catch (_: SecurityException) {
            false
        } catch (_: Exception) {
            false
        }
    }

    private fun stopPitchDetection() {
        isListeningPitch = false
    }

    private fun detectFundamentalFrequency(
        samples: FloatArray,
        count: Int,
        sampleRate: Double
    ): Double {
        val minFreq = 30.0
        val maxFreq = 1100.0
        val maxLag = min((sampleRate / minFreq).toInt(), count / 2)
        val minLag = maxOf((sampleRate / maxFreq).toInt(), 2)
        if (maxLag <= minLag) return 0.0

        val window = min(count / 2, 2048)
        val diff = FloatArray(maxLag + 1)
        for (lag in minLag..maxLag) {
            var sum = 0f
            for (i in 0 until window) {
                val d = samples[i] - samples[i + lag]
                sum += d * d
            }
            diff[lag] = sum
        }

        val cmnd = FloatArray(maxLag + 1) { 1.0f }
        var runningSum = 0f
        for (lag in 1..maxLag) {
            runningSum += diff[lag]
            if (runningSum > 0f && lag >= minLag) {
                cmnd[lag] = diff[lag] * lag / runningSum
            }
        }

        val threshold = 0.18f
        var bestLag = -1
        var lag = minLag
        while (lag < maxLag) {
            if (cmnd[lag] < threshold) {
                while (lag + 1 < maxLag && cmnd[lag + 1] < cmnd[lag]) {
                    lag++
                }
                bestLag = lag
                break
            }
            lag++
        }

        if (bestLag < 0) {
            var minVal = 999f
            for (l in minLag..maxLag) {
                if (cmnd[l] < minVal) {
                    minVal = cmnd[l]
                    bestLag = l
                }
            }
            if (minVal > 0.45f) return 0.0
        }

        if (bestLag <= minLag || bestLag >= maxLag) {
            return if (bestLag > 0) sampleRate / bestLag else 0.0
        }

        val s0 = cmnd[bestLag - 1].toDouble()
        val s1 = cmnd[bestLag].toDouble()
        val s2 = cmnd[bestLag + 1].toDouble()
        val denom = 2.0 * (2.0 * s1 - s2 - s0)
        var refinedLag = bestLag.toDouble()
        if (abs(denom) > 1e-9) {
            refinedLag += (s2 - s0) / denom
        }
        return sampleRate / refinedLag
    }
}

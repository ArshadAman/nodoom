package com.nodoom.no_doom

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import kotlin.concurrent.thread
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin
import kotlin.random.Random

/**
 * Zero-dependency offline calm audio synthesizer for No Doom.
 *
 * Synthesizes warm pentatonic marimba chimes, friendly Pookie chirps,
 * and looping ambient soundscapes (rain, campfire, wind) via AudioTrack.
 */
object CalmAudioEngine {
    private const val SAMPLE_RATE = 22050

    @Volatile
    private var ambientRunning = false
    private var ambientThread: Thread? = null

    fun playChime(type: String) {
        thread(isDaemon = true, name = "nodoom-chime") {
            try {
                val samples = when (type) {
                    "chime_complete" -> renderNotes(
                        freqs = doubleArrayOf(523.25, 659.25, 783.99), // C5, E5, G5
                        stepMs = 110,
                        noteDurationMs = 480,
                        gain = 0.22,
                    )
                    "chime_resist" -> renderNotes(
                        freqs = doubleArrayOf(659.25, 880.0), // E5, A5
                        stepMs = 95,
                        noteDurationMs = 360,
                        gain = 0.18,
                    )
                    else -> renderChirp(gain = 0.16) // pookie_chirp
                }
                playOneShotPcm(samples)
            } catch (_: Exception) {
                // Ignore audio hardware errors on locked/headless devices
            }
        }
    }

    fun startAmbient(soundscape: String) {
        stopAmbient()
        if (soundscape == "off" || soundscape.isBlank()) return

        ambientRunning = true
        ambientThread = thread(isDaemon = true, name = "nodoom-ambient") {
            val minBuf = AudioTrack.getMinBufferSize(
                SAMPLE_RATE,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
            ).coerceAtLeast(2048)

            val track = AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build(),
                )
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(SAMPLE_RATE)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build(),
                )
                .setBufferSizeInBytes(minBuf * 2)
                .setTransferMode(AudioTrack.MODE_STREAM)
                .build()

            try {
                track.play()
                val chunk = ShortArray(1024)
                var lp1 = 0.0
                var lp2 = 0.0
                var lfoPhase = 0.0
                var fade = 0.0
                val rng = Random(System.currentTimeMillis())

                while (ambientRunning) {
                    for (i in chunk.indices) {
                        val white = rng.nextDouble(-1.0, 1.0)
                        val sample = when (soundscape) {
                            "campfire" -> {
                                lp1 = lp1 * 0.96 + white * 0.04
                                val crackle = if (rng.nextInt(900) == 0) rng.nextDouble(0.25, 0.55) else 0.0
                                lp2 = lp2 * 0.65 + crackle * 0.35
                                (lp1 * 2.2 + lp2) * 0.25
                            }
                            "wind" -> {
                                lfoPhase += (2.0 * PI * 0.12) / SAMPLE_RATE
                                val swell = 0.45 + 0.55 * (0.5 + 0.5 * sin(lfoPhase))
                                lp1 = lp1 * 0.985 + white * 0.015
                                lp1 * 3.8 * swell * 0.22
                            }
                            else -> { // rain
                                lp1 = lp1 * 0.88 + white * 0.12
                                lp2 = lp2 * 0.95 + lp1 * 0.05
                                (lp1 * 0.5 + lp2 * 1.4) * 0.20
                            }
                        }
                        if (fade < 1.0) fade = (fade + 0.0004).coerceAtMost(1.0)
                        val pcm = (sample * fade * Short.MAX_VALUE)
                            .toInt()
                            .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                        chunk[i] = pcm.toShort()
                    }
                    track.write(chunk, 0, chunk.size)
                }
            } catch (_: Exception) {
                // Ignore audio interruption
            } finally {
                try {
                    track.stop()
                    track.release()
                } catch (_: Exception) {}
            }
        }
    }

    fun stopAmbient() {
        ambientRunning = false
        ambientThread = null
    }

    private fun renderNotes(
        freqs: DoubleArray,
        stepMs: Int,
        noteDurationMs: Int,
        gain: Double,
    ): ShortArray {
        val totalMs = stepMs * (freqs.size - 1) + noteDurationMs
        val totalSamples = (SAMPLE_RATE * totalMs) / 1000
        val out = DoubleArray(totalSamples)

        freqs.forEachIndexed { idx, freq ->
            val startSample = (SAMPLE_RATE * idx * stepMs) / 1000
            val durSamples = (SAMPLE_RATE * noteDurationMs) / 1000
            for (i in 0 until durSamples) {
                val pos = startSample + i
                if (pos >= totalSamples) break
                val t = i.toDouble() / SAMPLE_RATE
                val env = (1.0 - exp(-t * 120.0)) * exp(-t * 6.5)
                out[pos] += sin(2.0 * PI * freq * t) * env * gain
            }
        }
        return ShortArray(totalSamples) { idx ->
            (out[idx] * Short.MAX_VALUE)
                .toInt()
                .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                .toShort()
        }
    }

    private fun renderChirp(gain: Double): ShortArray {
        val durSamples = (SAMPLE_RATE * 160) / 1000
        var phase = 0.0
        return ShortArray(durSamples) { i ->
            val t = i.toDouble() / durSamples
            val freq = 460.0 + 240.0 * t
            phase += 2.0 * PI * freq / SAMPLE_RATE
            val env = sin(PI * t)
            (sin(phase) * env * gain * Short.MAX_VALUE)
                .toInt()
                .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                .toShort()
        }
    }

    private fun playOneShotPcm(samples: ShortArray) {
        val track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(SAMPLE_RATE)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build(),
            )
            .setBufferSizeInBytes(samples.size * 2)
            .setTransferMode(AudioTrack.MODE_STATIC)
            .build()
        track.write(samples, 0, samples.size)
        track.play()
        val durationMs = (samples.size * 1000L) / SAMPLE_RATE + 40L
        Thread.sleep(durationMs)
        track.stop()
        track.release()
    }
}

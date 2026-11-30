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
                // Pink-noise / multi-pole filter states
                var b0 = 0.0
                var b1 = 0.0
                var b2 = 0.0
                var lp1 = 0.0
                var lp2 = 0.0
                var bp1 = 0.0
                var bp2 = 0.0
                var lfoPhase = 0.0
                var lfoPhase2 = 0.0
                // Rain droplet state
                var dropAmp = 0.0
                var dropPhase = 0.0
                var dropFreq = 1200.0
                // Campfire crackle & pop state
                var crackleAmp = 0.0
                var popAmp = 0.0
                var popPhase = 0.0
                var fade = 0.0
                val rng = Random(System.currentTimeMillis())

                while (ambientRunning) {
                    for (i in chunk.indices) {
                        val white = rng.nextDouble(-1.0, 1.0)
                        // Paul Kellet's pink noise approximation for natural warmth
                        b0 = 0.99765 * b0 + white * 0.0990460
                        b1 = 0.96300 * b1 + white * 0.2965164
                        b2 = 0.57000 * b2 + white * 1.0526913
                        val pink = (b0 + b1 + b2 + white * 0.1848) * 0.14

                        val sample = when (soundscape) {
                            "campfire" -> {
                                // Deep warm hearth rumble + crisp wood crackles & pops
                                lp1 = lp1 * 0.993 + pink * 0.007
                                lp2 = lp2 * 0.94 + pink * 0.06
                                if (rng.nextInt(3200) == 0) {
                                    crackleAmp = rng.nextDouble(0.30, 0.70)
                                }
                                if (rng.nextInt(14000) == 0) {
                                    popAmp = rng.nextDouble(0.20, 0.45)
                                    popPhase = 0.0
                                }
                                crackleAmp *= 0.975
                                popPhase += (2.0 * PI * 320.0) / SAMPLE_RATE
                                popAmp *= 0.992
                                val crackle = white * crackleAmp * 0.65
                                val pop = sin(popPhase) * popAmp * 0.55
                                (lp1 * 4.5 + lp2 * 0.9 + crackle + pop) * 0.28
                            }
                            "wind" -> {
                                // Sweeping resonant bandpass gusts + soft airy overtone
                                lfoPhase += (2.0 * PI * 0.09) / SAMPLE_RATE
                                lfoPhase2 += (2.0 * PI * 0.21) / SAMPLE_RATE
                                val gust = 0.35 + 0.65 * (0.5 + 0.5 * sin(lfoPhase)) * (0.65 + 0.35 * sin(lfoPhase2))
                                val cutoff = 0.04 + 0.09 * gust
                                bp1 += cutoff * (pink - bp1 - bp2 * 0.55)
                                bp2 += cutoff * (bp1 - bp2)
                                val breeze = bp2 * (1.2 + 2.4 * gust)
                                breeze * 0.35
                            }
                            else -> { // rain: steady soft patter + distinct water droplets
                                lp1 = lp1 * 0.90 + pink * 0.10
                                lp2 = lp2 * 0.72 + pink * 0.28
                                if (rng.nextInt(2600) == 0) {
                                    dropAmp = rng.nextDouble(0.10, 0.24)
                                    dropFreq = rng.nextDouble(950.0, 2200.0)
                                    dropPhase = 0.0
                                }
                                dropPhase += (2.0 * PI * dropFreq) / SAMPLE_RATE
                                dropAmp *= 0.993
                                val droplet = sin(dropPhase) * dropAmp
                                (lp1 * 1.15 + lp2 * 0.45 + droplet) * 0.26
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

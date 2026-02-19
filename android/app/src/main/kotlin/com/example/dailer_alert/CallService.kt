package com.example.dailer_alert

import android.content.Intent
import android.telecom.Call
import android.telecom.InCallService
import android.util.Log
import android.media.MediaRecorder
import java.io.File

class CallService : InCallService() {

    private var recorder: MediaRecorder? = null
    private var isRecording = false

    override fun onCallAdded(call: Call) {
        super.onCallAdded(call)
        Log.d("CallService", "Incoming Call Added")
        currentCall = call
        
        // Interaction with Flutter would happen here via MethodChannel
    }

    override fun onCallRemoved(call: Call) {
        super.onCallRemoved(call)
        Log.d("CallService", "Call Removed")
        stopRecording()
        currentCall = null
    }

    fun startRecording(filePath: String) {
        if (isRecording) return
        try {
            recorder = MediaRecorder().apply {
                setAudioSource(MediaRecorder.AudioSource.VOICE_COMMUNICATION)
                setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                setOutputFile(filePath)
                prepare()
                start()
            }
            isRecording = true
            Log.d("CallService", "Recording started silently")
        } catch (e: Exception) {
            Log.e("CallService", "Failed to start recording: ${e.message}")
        }
    }

    fun stopRecording() {
        if (!isRecording) return
        recorder?.apply {
            stop()
            release()
        }
        recorder = null
        isRecording = false
    }

    fun detectCough() {
        // Amplitude monitoring implementation for "Cough" trigger
    }

    companion object {
        private var currentCall: Call? = null
        
        fun answer() {
            currentCall?.answer(0)
        }
        
        fun reject() {
            currentCall?.disconnect()
        }
    }
}

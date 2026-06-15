package com.polbernal.wavelength

import com.ryanheise.audioservice.AudioServiceActivity

// Extends AudioServiceActivity (not the default FlutterActivity) so audio_service
// — used by just_audio_background — can attach to the correct FlutterEngine.
// Required for background playback + lock-screen/notification controls (X2).
class MainActivity : AudioServiceActivity()

package com.example.my_friends_map

import android.app.Application
import com.yandex.mapkit.MapKitFactory

class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        MapKitFactory.setApiKey("bbbe664c-c872-44f5-9608-9df1f49a022f")
    }
}

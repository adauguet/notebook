package com.adauguet.notebook.networking

import android.util.Log
import com.google.gson.TypeAdapter
import com.google.gson.stream.JsonReader
import com.google.gson.stream.JsonWriter
import java.util.*

class PosixTypeAdapter : TypeAdapter<Date?>() {
    override fun write(out: JsonWriter, value: Date?) {
        if (value == null) {
            out.nullValue()
            return
        }
        out.value(value.time / 1000)
    }

    override fun read(`in`: JsonReader?): Date? {
        return if (`in` == null) {
            null
        } else Date(`in`.nextDouble().toLong() * 1000)
    }
}
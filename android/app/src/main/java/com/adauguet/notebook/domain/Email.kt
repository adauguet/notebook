package com.adauguet.notebook.domain

import android.util.Patterns
import com.google.gson.JsonElement
import com.google.gson.JsonPrimitive
import com.google.gson.JsonSerializationContext
import com.google.gson.JsonSerializer
import java.lang.reflect.Type

class Email(string: String) {
    private val raw: String

    init {
        require(Patterns.EMAIL_ADDRESS.matcher(string).matches()) {
            "Invalid email address"
        }
        raw = string
    }

    override fun toString() = raw
}

class EmailSerializer : JsonSerializer<Email> {
    override fun serialize(src: Email, typeOfSrc: Type, context: JsonSerializationContext?): JsonElement {
        return JsonPrimitive(src.toString())
    }
}
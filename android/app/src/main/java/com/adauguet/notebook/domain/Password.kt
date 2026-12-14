package com.adauguet.notebook.domain

import com.google.gson.JsonElement
import com.google.gson.JsonPrimitive
import com.google.gson.JsonSerializationContext
import com.google.gson.JsonSerializer
import java.lang.reflect.Type
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import com.adauguet.notebook.toHexString

class Password(email: String, string: String) {
    private val hash: ByteArray

    init {
        val salt = (email+"UQZbWhg2FFJ7da9e").toByteArray()
        val spec = PBEKeySpec(string.toCharArray(), salt, 4096, 256)
        val factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA1")
        try {
            hash = factory.generateSecret(spec).encoded
        } catch (e: java.security.spec.InvalidKeySpecException) {
            throw e
        }
    }

    override fun toString(): String = hash.toHexString()
}

class PasswordSerializer : JsonSerializer<Password> {
    override fun serialize(src: Password, typeOfSrc: Type, context: JsonSerializationContext?): JsonElement {
        return JsonPrimitive(src.toString())
    }
}
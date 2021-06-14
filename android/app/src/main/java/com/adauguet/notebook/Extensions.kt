package com.adauguet.notebook

import java.util.*

fun ByteArray.toHexString() = joinToString("") { "%02x".format(it) }

fun String.toTitleCase() = split(" ").joinToString(" ") { a ->
    a.lowercase(Locale.ROOT).replaceFirstChar {
            b -> if (b.isLowerCase()) b.titlecase(Locale.ROOT) else b.toString()
    }
}
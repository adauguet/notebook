package com.adauguet.notebook

fun ByteArray.toHexString() = joinToString("") { "%02x".format(it) }
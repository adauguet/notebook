package com.example.notebook

fun ByteArray.toHexString() = joinToString("") { "%02x".format(it) }
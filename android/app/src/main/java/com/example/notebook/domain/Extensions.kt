package com.example.notebook.domain

fun ByteArray.toHexString() = joinToString("") { "%02x".format(it) }
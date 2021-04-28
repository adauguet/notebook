package com.adauguet.notebook.domain

import java.net.URL
import java.util.*

data class SearchResult(
    val id: Int,
    val firstName: String,
    val lastName: String,
    val avatarURL: URL?,
    val state: State
) {
    sealed class State {
        object User : State()
        class Requested(val id: Int, val sentAt: Date): State()
        class Requesting(val id: Int, val receivedAt: Date, val ignoredAt: Date?): State()
        class Contact(val since: Date): State()
    }
}


package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName
import java.net.URL
import java.util.*

class SentRequest(
    @SerializedName("id") val id: Int,
    @SerializedName("first_name") val firstName: String,
    @SerializedName("last_name") val lastName: String,
    @SerializedName("avatar_url") val avatarURL: URL?,
    @SerializedName("sent_at") val sentAt: Date,
) {
    override fun toString(): String = "$id $firstName $lastName $avatarURL"
}
package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName
import java.net.URL
import java.util.*

class SentRequest(
    @SerializedName("id") val id: Int,
    @SerializedName("given_name") val givenName: String,
    @SerializedName("family_name") val familyName: String,
    @SerializedName("avatar_url") val avatarURL: URL?,
    @SerializedName("sent_at") val sentAt: Date,
) {
    override fun toString(): String = "$id $givenName $familyName $avatarURL"
}
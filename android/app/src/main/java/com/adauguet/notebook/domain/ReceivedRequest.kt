package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName
import java.net.URL
import java.util.*

class ReceivedRequest(
    @SerializedName("id") val id: Int,
    @SerializedName("first_name")  val firstName: String,
    @SerializedName("last_name")  val lastName: String,
    @SerializedName("avatar_url")  val avatarURL: URL?,
    @SerializedName("received_at") val receivedAt: Date,
    @SerializedName("ignored_at") val ignoredAt: Date?,
){
    override fun toString(): String = "$id $firstName $lastName $avatarURL"
}
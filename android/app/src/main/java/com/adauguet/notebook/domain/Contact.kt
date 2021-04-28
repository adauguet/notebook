package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName
import java.net.URL

class Contact(
    @SerializedName("id") val id: Int,
    @SerializedName("first_name") val firstName: String,
    @SerializedName("last_name") val lastName: String,
    @SerializedName("avatar_url") val avatarURL: URL?,
    @SerializedName("emails") val emails: List<String>,
    @SerializedName("phone_numbers") val phoneNumbers: List<String>,
    @SerializedName("addresses") val addresses: List<Address>)
{
    override fun toString(): String = "$id $firstName $lastName $avatarURL $emails $phoneNumbers $addresses"
}
package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName
import java.net.URL

data class User(
    @SerializedName("id") val id: Int,
    @SerializedName("first_name") var firstName: String,
    @SerializedName("last_name") var lastName: String,
    @SerializedName("avatar_url") val avatarURL: URL?,
    @SerializedName("emails") val emails: List<String>,
    @SerializedName("phone_numbers") var phoneNumbers: List<String>,
    @SerializedName("addresses") val addresses: List<Address>)
{
    override fun toString(): String = "$id $firstName $lastName $avatarURL $emails $phoneNumbers $addresses"
}
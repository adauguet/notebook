package com.example.notebook.domain

import com.google.gson.annotations.SerializedName
import java.net.URL

class User(
    @SerializedName("id") val id: Int,
    @SerializedName("first_name") var firstName: String,
    @SerializedName("last_name") var lastName: String,
    @SerializedName("avatar_url") val avatarURL: URL?,
    @SerializedName("emails") val emails: MutableList<String>,
    @SerializedName("phone_numbers") val phoneNumbers: MutableList<String>,
    @SerializedName("addresses") val addresses: MutableList<Address>)
{
    override fun toString(): String = "$id $firstName $lastName $avatarURL $emails $phoneNumbers $addresses"
}
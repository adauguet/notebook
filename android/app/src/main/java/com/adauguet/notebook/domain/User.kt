package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName
import java.net.URL

data class User(
    @SerializedName("id") val id: Int,
    @SerializedName("given_name") var givenName: String,
    @SerializedName("family_name") var familyName: String,
    @SerializedName("avatar_url") val avatarURL: URL?,
    @SerializedName("emails") val emails: List<String>,
    @SerializedName("phone_numbers") var phoneNumbers: List<String>,
    @SerializedName("addresses") val addresses: List<Address>)
{
    override fun toString(): String = "$id $givenName $familyName $avatarURL $emails $phoneNumbers $addresses"
}
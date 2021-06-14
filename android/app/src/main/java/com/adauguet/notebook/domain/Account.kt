package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName

data class Account(
    @SerializedName("given_name") val givenName: String,
    @SerializedName("family_name") val familyName: String,
    @SerializedName("email") val email: Email,
    @SerializedName("password") val password: Password)
package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName

data class Account(
    @SerializedName("first_name") val firstName: String,
    @SerializedName("last_name") val lastName: String,
    @SerializedName("email") val email: Email,
    @SerializedName("password") val password: Password)
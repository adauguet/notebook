package com.adauguet.notebook.domain

import com.google.gson.annotations.SerializedName

data class Address(
    @SerializedName("street") var street: String,
    @SerializedName("street_line_2") var streetLine2: String,
    @SerializedName("postal_code") var postalCode: String,
    @SerializedName("city") var city: String,
    @SerializedName("country") var country: String
){
    override fun toString(): String = "$street $streetLine2 $postalCode $city $country"

    companion object {
        val empty = Address(
            street = "",
            streetLine2 = "",
            postalCode = "",
            city = "",
            country = ""
        )
    }
}
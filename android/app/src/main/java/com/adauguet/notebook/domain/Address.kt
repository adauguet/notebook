package com.adauguet.notebook.domain

import android.os.Parcelable
import com.google.gson.annotations.SerializedName
import kotlinx.parcelize.Parcelize

@Parcelize
data class Address(
    @SerializedName("street") var street: String,
    @SerializedName("street_line_2") var streetLine2: String,
    @SerializedName("postal_code") var postalCode: String,
    @SerializedName("city") var city: String,
    @SerializedName("country") var country: String
): Parcelable {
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
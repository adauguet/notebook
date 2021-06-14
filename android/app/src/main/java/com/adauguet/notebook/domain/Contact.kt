package com.adauguet.notebook.domain

import android.os.Parcelable
import com.google.gson.*
import com.google.gson.annotations.SerializedName
import java.lang.reflect.Type
import java.net.URL
import kotlinx.parcelize.Parcelize

sealed class ContactEnum

@Parcelize
class ContactUser(
    @SerializedName("id") val id: Int,
    @SerializedName("prefix") val prefix: String?,
    @SerializedName("given_name") val givenName: String,
    @SerializedName("middle_name") val middleName: String?,
    @SerializedName("family_name") val familyName: String,
    @SerializedName("previous_family_name") val previousFamilyName: String?,
    @SerializedName("suffix") val suffix: String?,
    @SerializedName("avatar_url") val avatarURL: URL?,
    @SerializedName("phone_numbers") val phoneNumbers: List<String>,
    @SerializedName("emails") val emails: List<String>,
    @SerializedName("addresses") val addresses: List<Address>): Parcelable, ContactEnum() {
    override fun toString(): String = "$id $prefix $givenName $middleName $familyName $previousFamilyName $suffix $avatarURL $phoneNumbers $emails $addresses"
    }

@Parcelize
class ContactCard(
    @SerializedName("id") val id: Int,
    @SerializedName("prefix") val prefix: String,
    @SerializedName("given_name") val givenName: String,
    @SerializedName("middle_name") val middleName: String,
    @SerializedName("family_name") val familyName: String,
    @SerializedName("previous_family_name") val previousFamilyName: String,
    @SerializedName("suffix") val suffix: String,
    @SerializedName("nickname") val nickname: String,
    @SerializedName("phone_numbers") val phoneNumbers: List<String>,
    @SerializedName("emails") val emails: List<String>,
    @SerializedName("addresses") val addresses: List<Address>,
    @SerializedName("note") val note: String,
    @SerializedName("image_url") val imageURL: URL?): Parcelable, ContactEnum() {
    override fun toString(): String = "$id $prefix $givenName $middleName $familyName $previousFamilyName $suffix $nickname $phoneNumbers $emails $addresses $note $imageURL"
    }

class ContactEnumDeserializer: JsonDeserializer<ContactEnum> {
    @Throws(JsonParseException::class)
    override fun deserialize(
        json: JsonElement?,
        typeOfT: Type?,
        context: JsonDeserializationContext?
    ): ContactEnum {
        json?.asJsonObject?.let { jsonObject ->
            return deserializeContactEnum(context, jsonObject)
        }
        throw JsonParseException("could not convert json as json object")
    }
}

fun deserializeContactEnum(context: JsonDeserializationContext?, jsonObject: JsonObject): ContactEnum {
    context?.let { it: JsonDeserializationContext ->
        return when {
            jsonObject.has("user") -> it.deserialize<ContactUser>(jsonObject["user"], ContactUser::class.java)
            jsonObject.has("card") -> it.deserialize<ContactCard>(jsonObject["card"], ContactCard::class.java)
            else -> throw JsonParseException("could not deserialize contact: invalid json")
        }
    }
    throw JsonParseException("could not deserialize contact: context is nil")
}
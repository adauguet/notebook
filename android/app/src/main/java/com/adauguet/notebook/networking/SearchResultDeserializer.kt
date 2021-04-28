package com.adauguet.notebook.networking

import android.util.Log
import com.adauguet.notebook.domain.ReceivedRequest
import com.adauguet.notebook.domain.SearchResult
import com.adauguet.notebook.domain.SentRequest
import com.google.gson.*
import java.lang.reflect.Type
import java.net.URL
import java.util.*

class SearchResultDeserializer : JsonDeserializer<SearchResult?> {
    @Throws(JsonParseException::class)
    override fun deserialize(json: JsonElement, typeOfT: Type?, context: JsonDeserializationContext?): SearchResult {
        json.asJsonObject?.let { jsonObject ->
            val id = jsonObject["id"].asInt
            val firstName = jsonObject["first_name"].asString
            val lastName = jsonObject["last_name"].asString
            val avatarURL: URL? = context?.deserialize(jsonObject["avatar_url"], URL::class.java)
            val state = deserializeState(context, jsonObject)
            return SearchResult(
                id = id,
                firstName = firstName,
                lastName = lastName,
                avatarURL = avatarURL,
                state = state,
            )
        }
        throw JsonParseException("could not cast json element as json object")
    }
}

fun deserializeState(context: JsonDeserializationContext?, jsonObject: JsonObject): SearchResult.State {
    context?.let { it: JsonDeserializationContext ->
        return if (jsonObject.has("since")) {
            SearchResult.State.Contact(it.deserialize(jsonObject["since"], Date::class.java))
        } else if (jsonObject.has("sent_request")) {
            val sentRequest = jsonObject["sent_request"].asJsonObject
            SearchResult.State.Requested(sentRequest["id"].asInt, it.deserialize(sentRequest["sent_at"], Date::class.java))
        } else if (jsonObject.has("received_request")) {
            val receivedRequest = jsonObject["received_request"].asJsonObject
            val id = receivedRequest["id"].asInt
            val receivedAt: Date = it.deserialize(receivedRequest["received_at"], Date::class.java)
            var ignoredAt: Date? = null
            if (!receivedRequest["ignored_at"].isJsonNull) {
                ignoredAt = it.deserialize(receivedRequest["ignored_at"], Date::class.java)
            }
            SearchResult.State.Requesting(id, receivedAt, ignoredAt)
        } else {
            SearchResult.State.User
        }
    }
    throw JsonParseException("could not deserialize state")
}
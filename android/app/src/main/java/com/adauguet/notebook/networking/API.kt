package com.adauguet.notebook.networking

import com.adauguet.notebook.domain.*
import okhttp3.MultipartBody
import retrofit2.Call
import retrofit2.http.*

interface API {
    @GET("/login")
    fun connect(): Call<Void>

    @POST("/login")
    fun login(@Body auth: Auth): Call<Void>

    @DELETE("/login")
    fun logout(): Call<Void>

    @GET("/contacts")
    fun contacts(): Call<List<Contact>>

    @GET("/requests/received")
    fun receivedRequests(): Call<List<ReceivedRequest>>

    @GET("/requests/sent")
    fun sentRequests(): Call<List<SentRequest>>

    @PUT("/requests/accept")
    fun acceptRequest(@Body id: Int): Call<Void>

    @POST("/invites")
    fun invite(@Body email: Email): Call<Void>

    @GET("/user")
    fun user(): Call<User>

    @PUT("/user")
    fun user(@Body user: User): Call<Void>

    @POST("/account")
    fun createAccount(@Body account: Account): Call<Void>

    // "/users/search?query=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
    @GET("/users/search")
    fun search(@Query("query") query: String): Call<List<SearchResult>>

    @POST("/requests")
    fun createRequest(@Body id: Int): Call<Void>

    @HTTP(method = "DELETE", path = "/requests", hasBody = true)
    fun cancelRequest(@Body id: Int): Call<Void>

    @PUT("/requests/ignore")
    fun ignoreRequest(@Body id: Int): Call<Void>

    @GET("/contacts/{contactId}")
    fun contact(@Path("contactId") contactId: Int): Call<Contact>
}

interface GO {
    @Multipart
    @POST("/avatar")
    fun uploadAvatar(@Part filePart: MultipartBody.Part): Call<Void>
}
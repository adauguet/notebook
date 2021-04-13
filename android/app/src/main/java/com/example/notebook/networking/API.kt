package com.example.notebook.networking

import com.example.notebook.domain.*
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
}

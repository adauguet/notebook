package com.example.notebook.networking

import com.example.notebook.domain.Auth
import com.example.notebook.domain.Contact
import retrofit2.Call
import retrofit2.http.Body
import retrofit2.http.DELETE
import retrofit2.http.GET
import retrofit2.http.POST

interface API {
    @GET("/login")
    fun connect(): Call<Void>

    @POST("/login")
    fun login(@Body auth: Auth): Call<Void>

    @DELETE("/login")
    fun logout(): Call<Void>

    @GET("/contacts")
    fun contacts(): Call<List<Contact>>
}

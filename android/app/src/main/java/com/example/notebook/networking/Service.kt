package com.example.notebook.networking

import android.content.Context
import android.util.Log
import com.example.notebook.domain.*
import com.google.gson.GsonBuilder
import okhttp3.OkHttpClient
import retrofit2.Call
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import retrofit2.Callback
import retrofit2.Response

class Service(context: Context) {
    private val tag = "Service"

    private val gson = GsonBuilder()
            .registerTypeAdapter(Email::class.java, EmailSerializer())
            .registerTypeAdapter(Password::class.java, PasswordSerializer())
            .create()
    private val client: OkHttpClient = OkHttpClient()
            .newBuilder()
            .addInterceptor(AddCookiesInterceptor(context))
            .addInterceptor(ReceivedCookiesInterceptor(context))
            .build()
    private val api = Retrofit.Builder()
            .baseUrl("http://10.0.2.2:3000")
            .addConverterFactory(GsonConverterFactory.create(gson))
            .client(client)
            .build()
            .create(API::class.java)

    fun connect(failure: () -> Unit, success: () -> Unit) {
        api.connect().enqueue(object : Callback<Void> {
            override fun onFailure(call: Call<Void>, t: Throwable) {
                Log.e(tag, t.toString())
            }
            override fun onResponse(call: Call<Void>, response: Response<Void>) {
                if (response.isSuccessful) {
                    success()
                } else {
                    failure()
                }
            }
        })
    }

    fun login(auth: Auth, failure: (Int) -> Unit, success: () -> Unit) {
        api.login(auth).enqueue(object: Callback<Void> {
            override fun onFailure(call: Call<Void>, t: Throwable) {
                Log.e(tag, t.toString())
            }
            override fun onResponse(call: Call<Void>, response: Response<Void>) {
                if (response.isSuccessful) {
                    success()
                } else {
                    failure(response.code())
                }
            }
        })
    }

    fun contacts(success: (List<Contact>) -> Unit) {
        api.contacts().enqueue(object: Callback<List<Contact>> {
            override fun onResponse(call: Call<List<Contact>>, response: Response<List<Contact>>) {
                Log.v(tag, response.toString())
                response.body()?.let(success)
            }

            override fun onFailure(call: Call<List<Contact>>, t: Throwable) {
                Log.e(tag, t.toString())
            }
        })
    }

    fun logout(success: () -> Unit) {
        api.logout().enqueue(object: Callback<Void> {
            override fun onFailure(call: Call<Void>, t: Throwable) {
                Log.e(tag, t.toString())
            }
            override fun onResponse(call: Call<Void>, response: Response<Void>) {
                if (response.isSuccessful) {
                    Log.v(tag, "did log out successfully")
                    success()
                } else {
                    Log.v(tag, "could not log out")
                }
            }
        })
    }
}
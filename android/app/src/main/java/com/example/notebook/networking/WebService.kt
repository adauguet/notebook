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
import java.util.*

class WebService(context: Context) {
    private val tag = "Service"

    private val gson = GsonBuilder()
            .registerTypeAdapter(Email::class.java, EmailSerializer())
            .registerTypeAdapter(Password::class.java, PasswordSerializer())
            .registerTypeAdapter(Date::class.java, PosixTypeAdapter())
            .create()
    private val client: OkHttpClient = OkHttpClient()
            .newBuilder()
            .addInterceptor(AddCookiesInterceptor(context))
            .addInterceptor(ReceivedCookiesInterceptor(context))
            .build()
    private val api: API = Retrofit.Builder()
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

    fun receivedRequests(success: (MutableList<ReceivedRequest>) -> Unit) {
        api.receivedRequests().enqueue(object: Callback<List<ReceivedRequest>> {
            override fun onResponse(call: Call<List<ReceivedRequest>>, response: Response<List<ReceivedRequest>>) {
                response.body()?.let { list ->
                    success(list.toMutableList())
                }
            }

            override fun onFailure(call: Call<List<ReceivedRequest>>, t: Throwable) {
                Log.e(tag, t.toString())
            }
        })
    }

    fun sentRequests(success: (List<SentRequest>) -> Unit) {
        api.sentRequests().enqueue(object: Callback<List<SentRequest>> {
            override fun onResponse(
                call: Call<List<SentRequest>>,
                response: Response<List<SentRequest>>
            ) {
                response.body()?.let(success)
            }

            override fun onFailure(call: Call<List<SentRequest>>, t: Throwable) {
                Log.e(tag, t.toString())
            }
        })
    }

    fun acceptRequest(id: Int, success: () -> Unit) {
        api.acceptRequest(id = id).enqueue(object: Callback<Void> {
            override fun onResponse(call: Call<Void>, response: Response<Void>) {
                success()
            }

            override fun onFailure(call: Call<Void>, t: Throwable) {
                Log.e(tag, t.toString())
            }
        })
    }

    fun invite(email: Email, success: () -> Unit, failure: () -> Unit) {
        api.invite(email = email).enqueue(object: Callback<Void> {
            override fun onResponse(call: Call<Void>, response: Response<Void>) {
                success()
            }
            override fun onFailure(call: Call<Void>, t: Throwable) {
                Log.e(tag, t.toString())
                failure()
            }
        })
    }

    fun getUser(success: (User) -> Unit) {
        api.user().enqueue(object: Callback<User> {
            override fun onResponse(call: Call<User>, response: Response<User>) {
                response.body()?.let(success)
            }
            override fun onFailure(call: Call<User>, t: Throwable) {
                Log.e(tag, t.toString())
            }
        })
    }

    fun putUser(user: User, success: () -> Unit) {
        api.user(user).enqueue(object: Callback<Void> {
            override fun onResponse(call: Call<Void>, response: Response<Void>) {
                success()
            }

            override fun onFailure(call: Call<Void>, t: Throwable) {
                Log.e(tag, t.toString())
            }
        })
    }
}
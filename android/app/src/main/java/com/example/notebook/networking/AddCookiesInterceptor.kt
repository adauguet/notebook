package com.example.notebook.networking

import android.content.Context
import android.util.Log
import androidx.preference.PreferenceManager
import okhttp3.Interceptor
import okhttp3.Request
import okhttp3.Response
import java.io.IOException

class AddCookiesInterceptor(private val context: Context) : Interceptor {
    private val tag = "AddCookiesInterceptor"

    @Throws(IOException::class)
    override fun intercept(chain: Interceptor.Chain): Response {
        val builder: Request.Builder = chain.request().newBuilder()
        val preferences = PreferenceManager.getDefaultSharedPreferences(context).getStringSet(
            PREF_COOKIES, HashSet()) as HashSet<String>?
        for (cookie in preferences!!) {
            builder.addHeader("Cookie", cookie)
        }
        val request = builder.build()
        Log.v(tag, request.headers().toString())
        return chain.proceed(request)
    }

    companion object {
        const val PREF_COOKIES = "PREF_COOKIES"
    }
}
package com.example.notebook.networking

import android.content.Context
// import android.util.Log
import androidx.preference.PreferenceManager
import okhttp3.Interceptor
import okhttp3.Response
import java.io.IOException

class ReceivedCookiesInterceptor(private val context: Context) : Interceptor {
//    private val tag = "ReceivedCookiesInterceptor"

    @Throws(IOException::class)
    override fun intercept(chain: Interceptor.Chain): Response {
        val originalResponse = chain.proceed(chain.request())
        if (originalResponse.headers("Set-Cookie").isNotEmpty()) {
            val cookiesSet = PreferenceManager.getDefaultSharedPreferences(context).getStringSet("PREF_COOKIES", HashSet()) as HashSet<String>?
            for (header in originalResponse.headers("Set-Cookie")) {
                cookiesSet?.clear()
                cookiesSet?.add(header)
            }
            val editor = PreferenceManager.getDefaultSharedPreferences(context).edit()
            editor.putStringSet("PREF_COOKIES", cookiesSet).apply()
            editor.commit()
        }
        return originalResponse
    }
}

// fun parseCookies(response: Response) = Cookie.parseAll(response.request().url(), response.headers())
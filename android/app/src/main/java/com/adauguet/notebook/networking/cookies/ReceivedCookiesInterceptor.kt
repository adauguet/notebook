package com.adauguet.notebook.networking.cookies

import android.content.Context
import android.util.Log
// import android.util.Log
import androidx.preference.PreferenceManager
import okhttp3.Interceptor
import okhttp3.Response
import java.io.IOException
import android.content.SharedPreferences
import androidx.core.content.edit

class ReceivedCookiesInterceptor(private val context: Context) : Interceptor {
    private val tag = "ReceivedCookiesInterceptor"

    @Throws(IOException::class)
    override fun intercept(chain: Interceptor.Chain): Response {
        val originalResponse = chain.proceed(chain.request())
        if (originalResponse.headers("Set-Cookie").isNotEmpty()) {
            PreferenceManager.getDefaultSharedPreferences(context).edit {
                // The following two lines are needed because of a bug.
                // https://stackoverflow.com/questions/17469583/setstring-in-android-sharedpreferences-does-not-save-on-force-close/26315757#26315757
                this.remove(PREF_COOKIES)
                this.apply()
                this.putStringSet(PREF_COOKIES, originalResponse.headers("Set-Cookie").toHashSet())
            }
        }
        return originalResponse
    }

    companion object {
        const val PREF_COOKIES = "PREF_COOKIES"
    }
}

// fun parseCookies(response: Response) = Cookie.parseAll(response.request().url(), response.headers())
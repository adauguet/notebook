package com.adauguet.notebook.sync

import android.accounts.AbstractAccountAuthenticator
import android.accounts.Account
import android.accounts.AccountAuthenticatorResponse
import android.accounts.NetworkErrorException
import android.content.Context
import android.os.Bundle
import android.accounts.AccountManager
import android.util.Log
import com.adauguet.notebook.domain.Auth
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load

class Authenticator(val context: Context): AbstractAccountAuthenticator(context) {

    /** The tag used to log to adb console.  */
    private val tag = "Authenticator"

    // Editing properties is not supported
    override fun editProperties(r: AccountAuthenticatorResponse, s: String): Bundle {
        throw UnsupportedOperationException()
    }

    // Don't add additional accounts
    @Throws(NetworkErrorException::class)
    override fun addAccount(
        r: AccountAuthenticatorResponse,
        s: String,
        s2: String,
        strings: Array<String>,
        bundle: Bundle
    ): Bundle?  = null

    // Ignore attempts to confirm credentials
    @Throws(NetworkErrorException::class)
    override fun confirmCredentials(
        r: AccountAuthenticatorResponse,
        account: Account,
        bundle: Bundle
    ): Bundle?  = null

    // Getting an authentication token is not supported
    @Throws(NetworkErrorException::class)
    override fun getAuthToken(
        response: AccountAuthenticatorResponse,
        account: Account,
        authTokenType: String,
        bundle: Bundle
    ): Bundle {
        Log.v(tag, "getAuthToken()")
        // If the caller requested an authToken type we don't support, then
        // return an error
        if (authTokenType != "com.adauguet.notebook") {
            val result = Bundle()
            result.putString(AccountManager.KEY_ERROR_MESSAGE, "invalid authTokenType")
            return result
        }

        // Extract the username and password from the Account Manager, and ask
        // the server for an appropriate AuthToken.
        val am = AccountManager.get(context)
        val password = am.getPassword(account)
        if (password != null) {
            val webService = WebService(context)
            val auth = Auth(emailStr = account.name, passwordStr = password)
            load(webService.api.login(auth), failure = {
                response.onError(400, "failed to authenticate")
            }, success = {
                bundle.putString( AccountManager.KEY_ACCOUNT_NAME, account.name )
                bundle.putString( AccountManager.KEY_ACCOUNT_TYPE, account.type )
                response.onResult(bundle)
            })
        }
        return bundle
    }

    // Getting a label for the auth token is not supported
    override fun getAuthTokenLabel(s: String): String {
        throw UnsupportedOperationException()
    }

    // Updating user credentials is not supported
    @Throws(NetworkErrorException::class)
    override fun updateCredentials(
        r: AccountAuthenticatorResponse,
        account: Account,
        s: String,
        bundle: Bundle
    ): Bundle {
        throw UnsupportedOperationException()
    }

    // Checking features for the account is not supported
    @Throws(NetworkErrorException::class)
    override fun hasFeatures(
        r: AccountAuthenticatorResponse,
        account: Account,
        strings: Array<String>
    ): Bundle {
        throw UnsupportedOperationException()
    }
}
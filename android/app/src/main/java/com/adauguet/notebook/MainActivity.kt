package com.adauguet.notebook

import android.accounts.AccountManager
import android.content.ContentResolver
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.annotation.RequiresApi
import androidx.navigation.compose.*
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.ui.theme.NotebookTheme
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.FlowPreview

// Constants
// The authority for the sync adapter's content provider
// Maybe this should be linked to contacts contract
const val AUTHORITY = "com.android.contacts"
// An account type, in the form of a domain name
const val ACCOUNT_TYPE = "com.adauguet.notebook"

class MainActivity : ComponentActivity() {
    private val tag = "MainActivity"
    private val webService = WebService(this)

    @RequiresApi(Build.VERSION_CODES.M)
    @ExperimentalCoroutinesApi
    @FlowPreview
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        setContent {
            val navController = rememberNavController()
            NotebookTheme {
                NavHost(navController = navController, startDestination = "main") {
                    composable("main") {
                        webService.connect(failure = {
                            navController.navigate("login") {
                                popUpTo("main") { inclusive = true }
                            }
                        }, success = {
                            navController.navigate("home") {
                                popUpTo("main") { inclusive = true }
                            }
                        })
                    }
                    composable("login") {
                        LoginView(
                            webService = webService,
                            viewModel = LoginViewModel(
                                didLoginSuccessfully = {
                                    navController.navigate("home") {
                                        popUpTo("login") { inclusive = true }
                                    }
                                },
                                onClickForgotPassword = {
                                    navController.navigate("forgot-password")
                                },
                                onClickCreateAccount = {
                                    navController.navigate("create-account")
                                }
                            )
                        )
                    }
                    composable("home") {
                        HomeView(navController, didGrantWriteContactsPermission = {
                            startContactsSync()
                        })
                    }
                    composable("forgot-password") {
                        ForgotPasswordView()
                    }
                    composable("create-account") {
                        CreateAccountView(CreateAccountViewModel(webService))
                    }
                }
            }
        }
    }

    private fun startContactsSync() {
        val accountManager = getSystemService(Context.ACCOUNT_SERVICE) as AccountManager
        val accounts = accountManager.getAccountsByType(ACCOUNT_TYPE)

        if (accounts.size != 1) {
            Log.w(tag, "could not get a single account")
            Log.w(tag, accounts.toString())
            return
        }

        val account = accounts[0]
        // Pass the settings flags by inserting them in a bundle
        val settingsBundle = Bundle().apply {
            putBoolean(ContentResolver.SYNC_EXTRAS_MANUAL, true)
            putBoolean(ContentResolver.SYNC_EXTRAS_EXPEDITED, true)
        }
        /*
         * Request the sync for the default account, authority, and
         * manual sync settings
         */
        ContentResolver.requestSync(account, AUTHORITY, settingsBundle)
    }
}


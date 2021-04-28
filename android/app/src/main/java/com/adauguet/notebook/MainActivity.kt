package com.adauguet.notebook

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.navigation.compose.*
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.ui.theme.NotebookTheme
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.FlowPreview

class MainActivity : ComponentActivity() {
    private val webService = WebService(this)

    @ExperimentalCoroutinesApi
    @FlowPreview
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        setContent {
            val navController = rememberNavController()
            NotebookTheme {
                NavHost(navController = navController, startDestination = "main") {
                    composable("main") {
                        webService.connect(failure= {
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
                        HomeView(navController)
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
}


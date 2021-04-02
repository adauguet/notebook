package com.example.notebook

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.navigation.compose.*
import com.example.notebook.networking.Service
import com.example.notebook.ui.theme.NotebookTheme


class MainActivity : ComponentActivity() {
    // private val tag = "MainActivity"
    private val service = Service(this)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        setContent {
            val navController = rememberNavController()
            NotebookTheme {
                NavHost(navController = navController, startDestination = "main") {
                    composable("main") {
                        service.connect(failure= {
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
                        Login(service = service, viewModel = LoginViewModel {
                            navController.navigate("home") {
                                popUpTo("login") { inclusive = true }
                            }
                        })
                    }
                    composable("home") {
                        Home()
                    }
                }
            }
        }
    }
}


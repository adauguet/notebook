package com.example.notebook

import android.content.Context
import android.util.Log
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.*
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.ViewModel
import androidx.navigation.NavHostController
import androidx.navigation.compose.navigate
import androidx.navigation.compose.rememberNavController
import com.example.notebook.domain.*
import com.example.notebook.networking.Service
import com.example.notebook.ui.theme.Blue
import com.example.notebook.ui.theme.Red
import java.util.*

class LoginViewModel(private val navController: NavHostController): ViewModel() {
    private val tag = "LoginViewModel"

    fun login(context: Context, email: String, password: String) {
        Service(context).login(Auth(email, password), { code ->
            Log.e(tag, "could not log in: $code")
        }, {
            navController.navigate("contacts")
        })
    }

    fun forgotPassword() {
        Log.v(tag, "forgotPassword")
    }

    fun createAccount() {
        Log.v(tag, "createAccount")
    }
}

@Composable
fun Login(viewModel: LoginViewModel) {
    Column(
        modifier = Modifier.padding(16.dp),
        verticalArrangement = Arrangement.Center,
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        var email by rememberSaveable {
            mutableStateOf("person2@example.com")
        }
        var password by rememberSaveable {
            mutableStateOf("abcdefghijklmnopqrstuvwxyz")
        }
        val context = LocalContext.current
        Logo(size = 32.sp, modifier = Modifier.padding(32.dp))
        OutlinedTextField(
            value = email,
            onValueChange = { email = it },
            label = { Text("Email") },
            modifier = Modifier.fillMaxWidth(),
            singleLine = true
        )
        OutlinedTextField(
            value = password,
            onValueChange = { password = it },
            label = { Text("Password") },
            visualTransformation = PasswordVisualTransformation(),
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password),
            modifier = Modifier.fillMaxWidth(),
            singleLine = true
        )
        Spacer(Modifier.size(20.dp))
        Button(
            modifier = Modifier.fillMaxWidth(),
            onClick = { viewModel.login(context, email, password) }
        ) {
            ButtonLabel("Log in")
        }
        Spacer(Modifier.size(16.dp))
        TextButton(
            modifier = Modifier.fillMaxWidth(),
            onClick = { viewModel.forgotPassword() }
        ) {
            ButtonLabel("Forgot password?")
        }
        Spacer(Modifier.size(16.dp))
        Row(verticalAlignment = Alignment.CenterVertically) {
            Divider(modifier = Modifier.weight(1f))
            Text(
                modifier = Modifier.padding(10.dp),
                text = "OR",
                color = Color.Gray
            )
            Divider(modifier = Modifier.weight(1f))
        }
        Spacer(Modifier.size(16.dp))
        OutlinedButton(
            modifier = Modifier.fillMaxWidth(),
            onClick = { viewModel.createAccount() }
        ) {
            ButtonLabel("Create account")
        }
    }
}

@Composable
fun ButtonLabel(text: String) {
    Text(modifier = Modifier.padding(4.dp), text = text.toUpperCase(Locale.ROOT))
}

@Composable
fun Logo(size: TextUnit, modifier: Modifier) {
    Row(modifier = modifier) {
        Text("Co",
            color = Red,
            fontWeight = FontWeight.Black,
            fontSize = size
        )
        Text("Répertoire",
            color = Blue,
            fontWeight = FontWeight.Black,
            fontSize = size
        )
    }
}

@Preview(showSystemUi = true)
@Composable
fun LoginPreview() {
    Login(LoginViewModel(rememberNavController()))
}
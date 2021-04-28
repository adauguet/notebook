package com.adauguet.notebook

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
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.ViewModel
import com.adauguet.notebook.domain.*
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.ui.theme.Blue
import com.adauguet.notebook.ui.theme.Red
import java.util.*

class LoginViewModel(
    val didLoginSuccessfully: () -> Unit,
    val onClickForgotPassword: () -> Unit,
    val onClickCreateAccount: () -> Unit,
): ViewModel() {
    private val tag = "LoginViewModel"

    fun login(webService: WebService, email: String, password: String) {
        try {
            webService.login(Auth(email, password), { code ->
                Log.e(tag, "could not log in: $code")
            }, {
                didLoginSuccessfully()
            })
        } catch (e: Throwable) {
            Log.e(tag, e.toString())
        }
    }

    fun forgotPassword() {
        onClickForgotPassword()
    }

    fun createAccount() {
        onClickCreateAccount()
    }
}

@Composable
fun LoginView(webService: WebService, viewModel: LoginViewModel) {
    Column(
        modifier = Modifier
            .padding(16.dp)
            .fillMaxHeight(),
        verticalArrangement = Arrangement.Center,
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        var email by rememberSaveable {
            mutableStateOf(com.adauguet.notebook.BuildConfig.LOGIN_EMAIL)
        }
        var password by rememberSaveable {
            mutableStateOf(com.adauguet.notebook.BuildConfig.LOGIN_PASSWORD)
        }
        Logo(size = 32.sp, modifier = Modifier.padding(32.dp))
        OutlinedTextField(
            value = email,
            onValueChange = { email = it },
            label = { Text(stringResource(R.string.Login_Email)) },
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
            modifier = Modifier.fillMaxWidth(),
            singleLine = true
        )
        OutlinedTextField(
            value = password,
            onValueChange = { password = it },
            label = { Text(stringResource(R.string.Login_Password)) },
            visualTransformation = PasswordVisualTransformation(),
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password),
            modifier = Modifier.fillMaxWidth(),
            singleLine = true
        )
        Spacer(Modifier.size(20.dp))
        Button(
            modifier = Modifier.fillMaxWidth(),
            onClick = { viewModel.login(webService, email, password) }
        ) {
            ButtonLabel(stringResource(R.string.Login_LogIn))
        }
        Spacer(Modifier.size(16.dp))
        TextButton(
            modifier = Modifier.fillMaxWidth(),
            onClick = { viewModel.forgotPassword() }
        ) {
            ButtonLabel(stringResource(R.string.Login_ForgotPassword))
        }
        Spacer(Modifier.size(16.dp))
        Row(verticalAlignment = Alignment.CenterVertically) {
            Divider(modifier = Modifier.weight(1f))
            Text(
                modifier = Modifier.padding(10.dp),
                text = stringResource(R.string.Login_OR),
                color = Color.Gray
            )
            Divider(modifier = Modifier.weight(1f))
        }
        Spacer(Modifier.size(16.dp))
        OutlinedButton(
            modifier = Modifier.fillMaxWidth(),
            onClick = { viewModel.createAccount() }
        ) {
            ButtonLabel(stringResource(R.string.Login_CreateAccount))
        }
    }
}

@Composable
fun ButtonLabel(text: String) {
    Text(modifier = Modifier.padding(4.dp), text = text.toUpperCase(Locale.ROOT))
}

@Composable
fun Logo(size: TextUnit, modifier: Modifier = Modifier) {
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
    LoginView(webService = WebService(LocalContext.current), viewModel = LoginViewModel({}, {}, {}))
}
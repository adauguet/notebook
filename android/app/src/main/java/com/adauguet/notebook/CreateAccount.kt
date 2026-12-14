package com.adauguet.notebook

import android.util.Log
import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.runtime.*
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import com.adauguet.notebook.domain.Account
import com.adauguet.notebook.domain.Email
import com.adauguet.notebook.domain.Password
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load
import com.adauguet.notebook.ui.theme.Green
import com.adauguet.notebook.ui.theme.NotebookTheme

class CreateAccountViewModel(val webService: WebService, initialState: State = State.Idle): ViewModel() {
    private val tag = "CreateAccountViewModel"

    private val _state: MutableLiveData<State> = MutableLiveData(initialState)
    val state: LiveData<State> = _state

    enum class State {
        Idle,
        GivenNameIsEmpty,
        FamilyNameIsEmpty,
        PasswordIsTooShort,
        PasswordsDoNotMatch,
        PasswordHashingError,
        EmailIsInvalid,
        Loading,
        Failure,
        Success,
    }

    fun createAccount(givenName: String, familyName: String, emailStr: String, passwordStr: String, passwordConfirmStr: String) {
        if (givenName.isEmpty()) {
            _state.value = State.GivenNameIsEmpty
            return
        }
        if (familyName.isEmpty()) {
            _state.value = State.FamilyNameIsEmpty
            return
        }
        val email = try {
            Email(emailStr)
        } catch (e: Throwable) {
            _state.value = State.EmailIsInvalid
            Log.e(tag, e.toString())
            return
        }
        if (passwordStr.length < 8) {
            _state.value = State.PasswordIsTooShort
            return
        }
        if (passwordStr != passwordConfirmStr) {
            _state.value = State.PasswordsDoNotMatch
            return
        }
        val password = try {
            Password(emailStr, passwordStr)
        } catch (e: java.security.spec.InvalidKeySpecException) {
            _state.value = State.PasswordHashingError
            return
        }
        _state.value = State.Loading
        load(webService.api.createAccount(Account(givenName, familyName, email, password)), failure = {
            _state.value = State.Failure
        }, success = {
            _state.value = State.Success
        })
    }
}

@Composable
fun CreateAccountView(viewModel: CreateAccountViewModel) {
    var givenName by remember { mutableStateOf("") }
    var familyName by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var passwordConfirm by remember { mutableStateOf("") }
    val state by viewModel.state.observeAsState()

    when (state) {
        CreateAccountViewModel.State.Loading ->
            Box(
                modifier = Modifier.fillMaxSize(),
                contentAlignment = Alignment.Center,
            ) {
                Text(stringResource(R.string.CreateAccount_Loading), style = MaterialTheme.typography.h5)
            }
        CreateAccountViewModel.State.Success ->
            Box(
                modifier = Modifier.fillMaxSize(),
                contentAlignment = Alignment.Center
            ) {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    modifier = Modifier.width(300.dp)
                ) {
                    Icon(
                        imageVector = Icons.Filled.CheckCircle,
                        contentDescription = stringResource(R.string.CreateAccount_CheckCircle),
                        tint = Green,
                        modifier = Modifier.size(64.dp)
                    )
                    VerticalSpacer(height = 16.dp)
                    Text(
                        text = stringResource(R.string.CreateAccount_Success),
                        textAlign = TextAlign.Center,
                        style = MaterialTheme.typography.h5
                    )
                    VerticalSpacer(height = 16.dp)
                    Text(stringResource(R.string.CreateAccount_ConfirmationEmail))
                    VerticalSpacer(height = 16.dp)
                    Text(stringResource(R.string.CreateAccount_CheckInbox))
                }
            }
        else ->
            Column(
                verticalArrangement = Arrangement.Center,
                modifier = Modifier
                    .padding(12.dp)
                    .fillMaxSize()
                    .verticalScroll(ScrollState(0))
            ) {
                Row(
                    horizontalArrangement = Arrangement.Center,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Logo(size = 32.sp)
                }
                VerticalSpacer(height = 24.dp)
                Text(text = stringResource(R.string.CreateAccount_CreateAccount), style = MaterialTheme.typography.h5)
                VerticalSpacer(height = 24.dp)
                Row(modifier = Modifier.fillMaxWidth()) {
                    OutlinedTextField(
                        value = givenName,
                        label = { Text(stringResource(R.string.CreateAccount_FirstName)) },
                        onValueChange =  { givenName = it },
                        modifier = Modifier.weight(1f),
                    )
                    HorizontalSpacer(width = 6.dp)
                    OutlinedTextField(
                        value = familyName,
                        label = { Text(stringResource(R.string.CreateAccount_LastName)) },
                        onValueChange =  { familyName = it },
                        modifier = Modifier.weight(1f),
                    )
                }
                VerticalSpacer(height = 12.dp)
                OutlinedTextField(
                    value = email,
                    label = { Text(stringResource(R.string.CreateAccount_Email)) },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
                    onValueChange =  { email = it },
                    modifier = Modifier.fillMaxWidth(),
                )
                VerticalSpacer(height = 12.dp)
                Row(horizontalArrangement = Arrangement.SpaceEvenly) {
                    OutlinedTextField(
                        value = password,
                        label = { Text(stringResource(R.string.CreateAccount_Password)) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password),
                        onValueChange =  { password = it },
                        modifier = Modifier.weight(1f),
                    )
                    HorizontalSpacer(width = 6.dp)
                    OutlinedTextField(
                        value = passwordConfirm,
                        label = { Text(stringResource(R.string.CreateAccount_Confirm)) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password),
                        onValueChange =  { passwordConfirm = it },
                        modifier = Modifier.weight(1f),
                    )
                }
                VerticalSpacer(height = 6.dp)
                Text(
                    text = stringResource(R.string.CreateAccount_ThisPasswordProtects),
                    style = MaterialTheme.typography.caption
                )
                when (state) {
                    CreateAccountViewModel.State.PasswordIsTooShort ->
                        ErrorMessage(text = stringResource(R.string.CreateAccount_PasswordTooShort))
                    CreateAccountViewModel.State.PasswordsDoNotMatch ->
                        ErrorMessage(text = stringResource(R.string.CreateAccount_PasswordsDoNotMatch))
                    CreateAccountViewModel.State.GivenNameIsEmpty ->
                        ErrorMessage(text = stringResource(R.string.CreateAccount_FirstNameEmpty))
                    CreateAccountViewModel.State.FamilyNameIsEmpty ->
                        ErrorMessage(text = stringResource(R.string.CreateAccount_LastNameEmpty))
                    CreateAccountViewModel.State.EmailIsInvalid ->
                        ErrorMessage(text = stringResource(R.string.CreateAccount_EmailInvalid))
                    CreateAccountViewModel.State.Failure ->
                        ErrorMessage(text = stringResource(R.string.CreateAccount_AnErrorHasOccurred))
                    else ->
                        {}
                }
                VerticalSpacer(height = 24.dp)
                Row(horizontalArrangement = Arrangement.End, modifier = Modifier.fillMaxWidth()) {
                    Button(onClick = { viewModel.createAccount(givenName, familyName, email, password, passwordConfirm) }) {
                        ButtonLabel(text = stringResource(R.string.CreateAccount_CreateMyAccount))
                    }
                }
            }
    }
}

@Composable
fun ErrorMessage(text: String) {
    Column {
        VerticalSpacer(height = 6.dp)
        Text(text = text, color = Color.Red)
    }
}

@Composable
fun VerticalSpacer(height: Dp) {
    Spacer(modifier = Modifier.height(height))
}

@Composable
fun HorizontalSpacer(width: Dp) {
    Spacer(modifier = Modifier.width(width))
}

@Preview(backgroundColor = 0xFFFFFFFF, showBackground = true)
@Composable
fun CreateAccountPreview() {
    NotebookTheme {
        CreateAccountView(viewModel = CreateAccountViewModel(webService = WebService(LocalContext.current)))
    }
}

@Preview(backgroundColor = 0xFFFFFFFF, showBackground = true)
@Composable
fun CreateAccountLoadingPreview() {
    NotebookTheme {
        CreateAccountView(
            viewModel = CreateAccountViewModel(
                initialState = CreateAccountViewModel.State.Loading,
                webService = WebService(LocalContext.current)
            )
        )
    }
}

@Preview(backgroundColor = 0xFFFFFFFF, showBackground = true)
@Composable
fun CreateAccountLoadingSuccess() {
    NotebookTheme {
        CreateAccountView(
            viewModel = CreateAccountViewModel(
                initialState = CreateAccountViewModel.State.Success,
                webService = WebService(LocalContext.current)
            )
        )
    }
}
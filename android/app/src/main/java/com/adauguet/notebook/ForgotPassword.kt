package com.adauguet.notebook

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.Button
import androidx.compose.material.MaterialTheme
import androidx.compose.material.OutlinedTextField
import androidx.compose.material.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.sp
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.adauguet.notebook.ui.theme.NotebookTheme

@Composable
fun ForgotPasswordView() {
    var email by remember { mutableStateOf("") }
    Column(
        verticalArrangement = Arrangement.Center,
        modifier = Modifier
            .padding(12.dp)
            .fillMaxSize()
    ) {
        Row(
            horizontalArrangement = Arrangement.Center,
            modifier = Modifier.fillMaxWidth()
        ) {
            Logo(size = 32.sp)
        }
        VerticalSpacer(height = 24.dp)
        Text(stringResource(R.string.ForgotPassword_ResetYourPassword), style = MaterialTheme.typography.h5)
        VerticalSpacer(height = 24.dp)
        Text(stringResource(R.string.ForgotPassword_EnterYourEmail), style = MaterialTheme.typography.body1)
        OutlinedTextField(
            value = email,
            onValueChange = { email = it },
            label = { Text(stringResource(R.string.ForgotPassword_Email)) },
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
            modifier = Modifier.fillMaxWidth(),
            singleLine = true
        )
        VerticalSpacer(height = 24.dp)
        Row(
            horizontalArrangement = Arrangement.End,
            modifier = Modifier.fillMaxWidth()
        ) {
            Button(onClick = { /*TODO*/ }) {
                ButtonLabel(text = stringResource(R.string.ForgotPassword_ResetPassword))
            }
        }
    }
}

@Preview(backgroundColor = 0xFFFFFFFF, showBackground = true)
@Composable
fun ForgotPasswordPreview() {
    NotebookTheme {
        ForgotPasswordView()
    }
}
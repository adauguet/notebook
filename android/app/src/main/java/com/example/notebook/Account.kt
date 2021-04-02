package com.example.notebook

import android.content.Context
import android.util.Log
import androidx.compose.material.OutlinedButton
import androidx.compose.material.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalContext
import androidx.lifecycle.ViewModel
import com.example.notebook.networking.Service

class AccountViewModel: ViewModel() {
    private val tag = "AccountViewModel"

    fun logout(context: Context) {
        Service(context).logout {
            Log.v(tag, "did log out")
        }
    }
}

@Composable
fun Account(viewModel: AccountViewModel = AccountViewModel()) {
    val context = LocalContext.current
    OutlinedButton(onClick = { viewModel.logout(context) }) {
        Text("Log out")
    }
}
package com.example.notebook

import android.content.Context
import androidx.compose.material.Divider
import androidx.compose.material.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.lifecycle.ViewModel
import com.example.notebook.networking.WebService
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.material.Icon
import androidx.compose.material.Scaffold
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color

class AccountViewModel(val onClickDetails: () -> Unit, val onClickLogOut: () -> Unit): ViewModel() {
    fun logout(context: Context) {
        WebService(context).logout {
            onClickLogOut()
        }
    }
}

@Composable
fun AccountView(viewModel: AccountViewModel) {
    val context = LocalContext.current
    Scaffold(topBar = { SimpleTopBar(title = "Account") }) {
        Column(verticalArrangement = Arrangement.Center, modifier = Modifier.padding(12.dp)) {
            Row(
                horizontalArrangement = Arrangement.SpaceBetween,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(12.dp)
                    .clickable {
                        viewModel.onClickDetails()
                    }
            ) {
                Text("My details")
                Icon(Icons.Filled.ChevronRight, contentDescription = "chevron right")
            }
            Divider(startIndent = 12.dp)
            Row(horizontalArrangement = Arrangement.SpaceBetween, modifier = Modifier
                .fillMaxWidth()
                .padding(12.dp)) {
                Text("Version")
                Text(context.packageManager.getPackageInfo(context.packageName, 0).versionName)
            }
            Divider(startIndent = 12.dp)
            Text("Log out", color = Color.Red, modifier = Modifier
                .padding(12.dp)
                .clickable {
                    viewModel.logout(context)
                })
        }
    }
}
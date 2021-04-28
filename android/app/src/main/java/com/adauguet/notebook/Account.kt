package com.adauguet.notebook

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Log
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.lifecycle.ViewModel
import com.adauguet.notebook.networking.WebService
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.Edit
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import com.adauguet.notebook.domain.User
import com.adauguet.notebook.ui.theme.Blue
import com.google.accompanist.glide.GlideImage


class AccountViewModel(webService: WebService, val onClickDetails: () -> Unit, val onClickLogOut: () -> Unit): ViewModel() {
    private val _user: MutableLiveData<User> = MutableLiveData<User>()
    val user: LiveData<User> = _user

    init {
        webService.getUser { user ->
            _user.value = user
        }
    }

    fun logout(context: Context) {
        WebService(context).logout {
            onClickLogOut()
        }
    }
}

@Composable
fun AccountView(viewModel: AccountViewModel) {
    val context = LocalContext.current
    val image = remember { mutableStateOf<Bitmap?>(null) }
    val getContent = rememberLauncherForActivityResult(contract = ActivityResultContracts.GetContent()) { uri ->
        image.value = BitmapFactory.decodeStream(context.contentResolver.openInputStream(uri))
    }
    val user by viewModel.user.observeAsState()
    Scaffold(topBar = { SimpleTopBar(stringResource(R.string.Account_Account)) }) {
        Column(verticalArrangement = Arrangement.Center, modifier = Modifier.padding(12.dp)) {
            Row(
                horizontalArrangement = Arrangement.Center,
                modifier = Modifier.fillMaxWidth()
            ) {
                if (image.value == null) {
                    GlideImage(
                        data = user?.avatarURL ?: "",
                        contentDescription = "",
                        error = {
                            Icon(
                                imageVector = Icons.Filled.AccountCircle,
                                contentDescription = stringResource(R.string.Contacts_Avatar),
                                tint = Color.LightGray,
                                modifier = Modifier
                                    .size(96.dp)
                                    .background(Blue)
                            )
                        },
                        modifier = Modifier
                            .padding(12.dp)
                            .size(200.dp)
                            .clip(CircleShape)
                    )
                } else {
                    Image(
                        bitmap = image.value!!.asImageBitmap(),
                        contentDescription = null,
                        modifier = Modifier
                            .padding(12.dp)
                            .size(200.dp)
                            .clip(CircleShape)
                    )
                }
                IconButton(onClick = {
                    getContent.launch("image/*")
                }) {
                    Icon(Icons.Filled.Edit, contentDescription = null)
                }
            }
            Row(
                horizontalArrangement = Arrangement.SpaceBetween,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(12.dp)
                    .clickable {
                        viewModel.onClickDetails()
                    }
            ) {
                Text(stringResource(R.string.Account_MyDetails))
                Icon(Icons.Filled.ChevronRight, contentDescription = stringResource(R.string.Account_ChevronRight))
            }
            Divider(startIndent = 12.dp)
            Row(
                horizontalArrangement = Arrangement.SpaceBetween,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(12.dp)
            ) {
                Text(stringResource(R.string.Account_Version))
                Text(context.packageManager.getPackageInfo(context.packageName, 0).versionName)
            }
            Divider(startIndent = 12.dp)
            Text(
                stringResource(R.string.Account_LogOut),
                color = Color.Red,
                modifier = Modifier
                    .padding(12.dp)
                    .clickable {
                        viewModel.logout(context)
                    }
            )
        }
    }
}
package com.adauguet.notebook

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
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
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.stringResource
import androidx.core.content.ContextCompat
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import com.adauguet.notebook.networking.load
import com.adauguet.notebook.ui.theme.Blue
import okhttp3.MediaType
import okhttp3.MultipartBody
import okhttp3.RequestBody
import java.net.URL
import java.io.*
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.google.accompanist.glide.rememberGlidePainter
import com.google.accompanist.imageloading.ImageLoadState

sealed class ImageState {
    object Empty: ImageState()
    class Url(val url: URL): ImageState()
    class Data(val bitmap: Bitmap): ImageState()
}

class AccountViewModel(val webService: WebService, val onClickDetails: () -> Unit, val onClickLogOut: () -> Unit): ViewModel() {
    private val tag = "AccountViewModel"
    private val _image: MutableLiveData<ImageState> = MutableLiveData<ImageState>()
    val image: LiveData<ImageState> = _image

    init {
        webService.getUser { user ->
            user.avatarURL?.let { url ->
                _image.value = ImageState.Url(url)
            }
        }
    }

    fun logout(context: Context) {
        WebService(context).logout {
            onClickLogOut()
        }
    }

    fun didChooseImage(context: Context, uri: Uri) {
        val bitmap = BitmapFactory.decodeStream(context.contentResolver.openInputStream(uri))
        _image.value = ImageState.Data(bitmap)

        // create a file to write bitmap data
        val f = File(context.cacheDir, "avatar.png")
        f.createNewFile()

        // Convert bitmap to byte array
        val bos = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 0, bos)
        val bitmapData = bos.toByteArray()

        // write the bytes in file
        var fos: FileOutputStream? = null
        try {
            fos = FileOutputStream(f)
        } catch (e: FileNotFoundException) {
            e.printStackTrace()
        }
        try {
            fos?.write(bitmapData)
            fos?.flush()
            fos?.close()
        } catch (e: IOException) {
            e.printStackTrace()
        }

        val reqFile = RequestBody.create(MediaType.parse("image/*"), f)
        val body = MultipartBody.Part.createFormData("avatar", f.name, reqFile)

        load(webService.cardDAV.uploadAvatar(body), failure = {
            Log.v(tag, "could not upload avatar")
        }, success = {
            Log.v(tag, "did upload avatar")
        })
    }
}

@Composable
fun AccountView(viewModel: AccountViewModel, didGrantReadWriteContactsPermission: () -> Unit) {
    val context = LocalContext.current
    val imageState by viewModel.image.observeAsState(initial = ImageState.Empty)
    val tag = "AccountView"

    val getContent = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri ->
        uri?.let { it ->
            viewModel.didChooseImage(context, it)
        }
    }

    fun checkPermissions(): Boolean {
        return listOf(Manifest.permission.WRITE_CONTACTS, Manifest.permission.READ_CONTACTS).all { permission ->
            ContextCompat.checkSelfPermission(context, permission) == PackageManager.PERMISSION_GRANTED
        }
    }

    var isPermissionGranted by rememberSaveable { mutableStateOf(checkPermissions()) }

    val launcher = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { permissions ->
        if (permissions[Manifest.permission.WRITE_CONTACTS] == true && permissions[Manifest.permission.READ_CONTACTS] == true) {
            Log.d(tag,"Permission granted")
            isPermissionGranted = checkPermissions()
            didGrantReadWriteContactsPermission()
        } else {
            Log.d(tag,"Permission denied")
        }
    }

    Scaffold(topBar = { SimpleTopBar(stringResource(R.string.Account_Account)) }) {
        Column(verticalArrangement = Arrangement.Center, modifier = Modifier.padding(12.dp)) {
            Box(modifier = Modifier.fillMaxWidth()) {
                Row(
                    horizontalArrangement = Arrangement.Center,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    when (imageState) {
                        is ImageState.Empty ->
                            Box(modifier = Modifier
                                .padding(12.dp)
                                .clip(CircleShape)
                            ) {
                                Box(modifier = Modifier
                                    .size(200.dp)
                                    .background(Color.LightGray)
                                ) {}
                            }
                        is ImageState.Url -> {
                            Box {
                                val painter = rememberGlidePainter(
                                    request = (imageState as ImageState.Url).url,
                                    shouldRefetchOnSizeChange = { _, _ -> false },
                                )
                                Image(
                                    painter = painter,
                                    contentDescription = "Profile picture",
                                    modifier = Modifier
                                        .padding(12.dp)
                                        .size(200.dp)
                                        .clip(CircleShape),
                                    contentScale = ContentScale.Crop,
                                )
                                when (painter.loadState) {
                                    is ImageLoadState.Error ->
                                        Icon(
                                            imageVector = Icons.Filled.AccountCircle,
                                            contentDescription = stringResource(R.string.Contacts_Avatar),
                                            tint = Color.LightGray,
                                            modifier = Modifier
                                                .size(96.dp)
                                                .background(Blue)
                                        )
                                    else ->
                                        Unit
                                }
                            }
                        }
                        is ImageState.Data ->
                            Image(
                                contentScale = ContentScale.Crop,
                                bitmap = (imageState as ImageState.Data).bitmap.asImageBitmap(),
                                contentDescription = null,
                                modifier = Modifier
                                    .padding(12.dp)
                                    .size(200.dp)
                                    .clip(CircleShape)
                            )
                    }
                }
                Row(horizontalArrangement = Arrangement.End, modifier = Modifier.fillMaxWidth()) {
                    IconButton(onClick = {
                        getContent.launch("image/*")
                    }) {
                        Icon(Icons.Filled.Edit, contentDescription = null, tint = Color.Gray)
                    }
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
            Divider(startIndent = 12.dp)
            if (isPermissionGranted) {
                Text(
                    text = stringResource(id = R.string.Account_YourContactsAreNowSyncedWithAndroid),
                    style = MaterialTheme.typography.caption,
                    modifier = Modifier.padding(12.dp)
                )
                Button(onClick = { didGrantReadWriteContactsPermission() }, modifier = Modifier.padding(12.dp)) {
                    Text(stringResource(id = R.string.Account_SyncYourContactsManually))
                }
            } else {
                Button(onClick = {
                    launcher.launch(arrayOf(Manifest.permission.READ_CONTACTS, Manifest.permission.WRITE_CONTACTS))
                }, modifier = Modifier.padding(12.dp)) {
                    Text(text = stringResource(id = R.string.Account_SyncMyContactsWithAndroid))
                }
            }
        }
    }
}
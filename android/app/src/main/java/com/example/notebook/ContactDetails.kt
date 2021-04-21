package com.example.notebook

import android.util.Log
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import com.example.notebook.domain.Address
import com.example.notebook.domain.Contact
import com.example.notebook.networking.WebService
import com.example.notebook.networking.load
import com.example.notebook.ui.theme.Blue
import com.google.accompanist.glide.GlideImage
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import androidx.compose.ui.platform.LocalContext

class ContactDetailsViewModel(webService: WebService, contactId: Int): ViewModel() {
    private val tag = "ContactDetailsViewModel"

    private val _contact = MutableLiveData<Contact>()
    val contact: LiveData<Contact> = _contact

    init {
        load(webService.api.contact(contactId), failure = {
            Log.e(tag, "could not load contact details")
        }, success = { contact ->
            _contact.value = contact
        })
    }
}

@Composable
fun ContactDetailsView(viewModel: ContactDetailsViewModel) {
    val contact by viewModel.contact.observeAsState()
    contact?.let { ContactView(it) }
}

@Composable
private fun ContactView(contact: Contact) {
    Column(modifier = Modifier.fillMaxWidth()) {
        Row(
            horizontalArrangement = Arrangement.Center,
            modifier = Modifier.fillMaxWidth()
        ) {
            GlideImage(
                data = contact.avatarURL ?: "",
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
        }
        Row(
            horizontalArrangement = Arrangement.Center,
            modifier = Modifier.fillMaxWidth()
        ) {
            Text(
                text = "${contact.firstName} ${contact.lastName}",
                fontWeight = FontWeight.Bold,
                fontSize = 32.sp,
            )
        }
        Column {
            contact.emails.forEach { email ->
                Card(
                    elevation = 3.dp,
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(8.dp)
                ) {
                    Box(modifier = Modifier.padding(16.dp)) {
                        Text(email)
                    }
                }
            }
        }
        Column {
            contact.phoneNumbers.forEach { phoneNumber ->
                Card(
                    elevation = 3.dp,
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(8.dp)
                ) {
                    Box(modifier = Modifier.padding(16.dp)) {
                        val context = LocalContext.current
                        TextButton(onClick = {
                            try {
                                context.startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:$phoneNumber")))
                            } catch (activityException: ActivityNotFoundException) {
                                Log.e("Calling a Phone Number", "Call failed", activityException)
                            }
                        }) {
                            Text(phoneNumber)
                        }
                    }
                }
            }
        }
        Column {
            contact.addresses.forEach { address ->
                AddressView(address = address)
            }
        }
    }
}

@Composable
fun AddressView(address: Address) {
    Card(
        elevation = 3.dp,
        modifier = Modifier
            .fillMaxWidth()
            .padding(8.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            if (address.street.isNotEmpty()) {
                Text(address.street)
            }
            if (address.streetLine2.isNotEmpty()) {
                Text(address.streetLine2)
            }
            Text("${address.postalCode} ${address.city}")
            if (address.country.isNotEmpty()) {
                Text(address.country)
            }
        }
    }
}
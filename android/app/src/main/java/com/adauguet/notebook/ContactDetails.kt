package com.adauguet.notebook

import android.util.Log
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
import com.adauguet.notebook.domain.Address
import com.adauguet.notebook.domain.Contact
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load
import com.adauguet.notebook.ui.theme.Blue
import com.google.accompanist.glide.GlideImage
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.*
import androidx.compose.foundation.gestures.ScrollableState
import androidx.compose.foundation.gestures.scrollable
import androidx.compose.material.icons.outlined.Call
import androidx.compose.material.icons.outlined.Email
import androidx.compose.ui.platform.LocalContext
import androidx.core.content.ContextCompat
import androidx.core.content.ContextCompat.startActivity
import androidx.core.content.ContextCompat.startActivity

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
    val context = LocalContext.current
    val scrollState = rememberScrollState()

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(scrollState)
    ) {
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
        Column(modifier = Modifier.padding(32.dp)) {
            contact.phoneNumbers.forEach { phoneNumber ->
                Column(modifier = Modifier.padding(vertical = 8.dp)) {
                    Text("Phone number", style = MaterialTheme.typography.caption)
                    Text(
                        text = phoneNumber,
                        style = MaterialTheme.typography.body1,
                        fontWeight = FontWeight.SemiBold,
                        color = Blue,
                        modifier = Modifier.clickable {
                            try {
                                context.startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:$phoneNumber")))
                            } catch (activityException: ActivityNotFoundException) {
                                Log.e("Calling a Phone Number", "Call failed", activityException)
                            }
                        }
                    )
                }
            }
            contact.emails.forEach { email ->
                Column(modifier = Modifier.padding(vertical = 8.dp)) {
                    Text("Email", style = MaterialTheme.typography.caption)
                    Text(
                        text = email,
                        style = MaterialTheme.typography.body1,
                        fontWeight = FontWeight.SemiBold,
                        color = Blue,
                        modifier = Modifier.clickable {
                            val intent = Intent(Intent.ACTION_SENDTO)
                            intent.data = Uri.parse("mailto:") // only email apps should handle this
                            intent.putExtra(Intent.EXTRA_EMAIL, arrayOf(email))
                            context.startActivity(intent)
                        }
                    )
                }
            }
            contact.addresses.forEach { address ->
                Column(modifier = Modifier.padding(vertical = 8.dp)) {
                    Text("Address", style = MaterialTheme.typography.caption)
                    if (address.street.isNotEmpty()) {
                        Text(address.street, style = MaterialTheme.typography.body1, fontWeight = FontWeight.SemiBold)
                    }
                    if (address.streetLine2.isNotEmpty()) {
                        Text(address.streetLine2, style = MaterialTheme.typography.body1, fontWeight = FontWeight.SemiBold)
                    }
                    Text("${address.postalCode} ${address.city}", style = MaterialTheme.typography.body1, fontWeight = FontWeight.SemiBold)
                    if (address.country.isNotEmpty()) {
                        Text(address.country, style = MaterialTheme.typography.body1, fontWeight = FontWeight.SemiBold)
                    }
                }
            }
        }
    }
}
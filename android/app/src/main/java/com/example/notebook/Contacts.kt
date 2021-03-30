package com.example.notebook

import android.content.Context
import android.util.Log
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.Text
import androidx.compose.material.contentColorFor
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import com.example.notebook.domain.Contact
import com.example.notebook.networking.Service
import com.google.accompanist.glide.GlideImage

class ContactsViewModel(context: Context): ViewModel() {
    private val tag = "ContactsViewModel"

    private val _contacts = MutableLiveData<List<Contact>>()
    val contacts: LiveData<List<Contact>> = _contacts

    init {
        Service(context).contacts { contacts ->
            _contacts.value = contacts
        }
    }
}

@Composable
fun Contacts(viewModel: ContactsViewModel) {
    val contacts by viewModel.contacts.observeAsState()

    LazyColumn {
        items(items = contacts ?: listOf(), itemContent = { contact ->
            ContactRow(contact)
        })
    }
}

@Composable
fun ContactRow(contact: Contact) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        GlideImage(
            data = contact.avatarURL!!,
            contentDescription = null,
            modifier = Modifier
                .clip(CircleShape)
                .size(width = 48.dp, height = 48.dp),
            error = {
                Log.v("ContactRow", "error")
                Image(painter = painterResource(id = R.drawable.ic_launcher_background), contentDescription = null)
            }
        )
        Spacer(Modifier.width(12.dp))
        Text(fontWeight = FontWeight.Bold, fontSize = 18.sp , text = contact.lastName)
        Spacer(Modifier.width(5.dp))
        Text(fontSize = 18.sp, text = contact.firstName)
    }
}

@Preview
@Composable
fun ContactsPreview() {
    Contacts(ContactsViewModel(LocalContext.current))
}

@Preview(showBackground = true, backgroundColor = 0xFFFFFFFF)
@Composable
fun ContactRowPreview() {
    ContactRow(contact = Contact(
        id = 1,
        firstName = "Antoine",
        lastName = "DAUGUET",
        avatarURL = null,
        emails = listOf(),
        phoneNumbers = listOf()
    ))
}
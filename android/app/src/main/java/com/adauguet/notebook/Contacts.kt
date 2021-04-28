package com.adauguet.notebook

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.outlined.Add
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import com.adauguet.notebook.domain.Contact
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load
import com.adauguet.notebook.ui.theme.Blue
import com.adauguet.notebook.ui.theme.NotebookTheme
import com.google.accompanist.glide.GlideImage

class ContactsViewModel(webService: WebService): ViewModel() {

    private val _contacts = MutableLiveData<List<Contact>>()
    val contacts: LiveData<List<Contact>> = _contacts

    init {
        load(webService.api.contacts(), failure = {}, success = { contacts ->
            _contacts.value = contacts
        })
    }
}

@Composable
fun ContactsView(viewModel: ContactsViewModel, onSelectContact: (Contact) -> Unit, onClickAdd: () -> Unit) {
    val contacts by viewModel.contacts.observeAsState()
    Scaffold(
        topBar = { SimpleTopBar(stringResource(R.string.Contacts_Contacts)) },
        floatingActionButton = {
            FloatingActionButton(onClick = onClickAdd) {
                Icon(
                    imageVector = Icons.Outlined.Add,
                    contentDescription = stringResource(R.string.Contacts_Add),
                    tint = Color.White,
                    modifier = Modifier.size(32.dp)
                )
            }
        },
        content = {
            LazyColumn {
                items(items = contacts ?: listOf(), itemContent = { contact ->
                    ContactRow(contact, onSelectContact)
                })
            }
        }
    )
}

@Composable
private fun ContactRow(contact: Contact, onClick: (Contact) -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .clickable { onClick(contact) }
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        GlideImage(
            data = contact.avatarURL ?: "",
            contentDescription = stringResource(R.string.Contacts_Avatar),
            error = {
                Icon(
                    imageVector = Icons.Filled.AccountCircle,
                    contentDescription = stringResource(R.string.Contacts_Avatar),
                    tint = Color.LightGray,
                    modifier = Modifier
                        .size(12.dp)
                        .background(Blue)
                )
            },
            modifier = Modifier
                .size(48.dp)
                .clip(CircleShape),
        )
        Text(
            text = contact.lastName,
            style = MaterialTheme.typography.body1,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(start = 12.dp, end = 5.dp)
        )
        Text(
            text = contact.firstName,
            style = MaterialTheme.typography.body1
        )
    }
    Divider(startIndent = 12.dp)
}

@Preview
@Composable
fun ContactsViewPreview() {
    NotebookTheme {
        ContactsView(
            viewModel = ContactsViewModel(
                webService = WebService(
                    context = LocalContext.current
                )
            ),
            onSelectContact = {},
            onClickAdd = {}
        )
    }
}
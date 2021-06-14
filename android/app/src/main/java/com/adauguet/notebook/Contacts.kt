package com.adauguet.notebook

import android.os.Bundle
import android.util.Log
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Add
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import androidx.navigation.NavController
import androidx.navigation.compose.navArgument
import androidx.navigation.compose.rememberNavController
import com.adauguet.notebook.domain.ContactCard
import com.adauguet.notebook.domain.ContactEnum
import com.adauguet.notebook.domain.ContactUser
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load
import com.adauguet.notebook.ui.theme.Blue
import com.adauguet.notebook.ui.theme.NotebookTheme
import com.google.accompanist.glide.rememberGlidePainter
import java.util.*

class ContactsViewModel(webService: WebService): ViewModel() {

    private val _contacts = MutableLiveData<List<ContactEnum>>()
    val contacts: LiveData<List<ContactEnum>> = _contacts

    init {
        load(webService.api.contacts(), failure = {
            Log.w("ContactsViewModel", "could not load contacts")
        }, success = { contacts ->
            Log.w("ContactsViewModel", "did load contacts")
            _contacts.value = contacts
        })
    }
}

@Composable
fun ContactsView(viewModel: ContactsViewModel, navController: NavController, onClickAdd: () -> Unit) {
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
                    when (contact) {
                        is ContactUser ->
                            ContactUserRow(contact, navController)
                        is ContactCard ->
                            ContactCardRow(contact, navController)
                    }
                })
            }
        }
    )
}

@Composable
private fun ContactCardRow(card: ContactCard, navController: NavController) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .clickable {
                navController.currentBackStackEntry?.arguments = Bundle()
                navController.currentBackStackEntry?.arguments?.putParcelable("card", card)
                navController.navigate("card_details")
            }
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        Box(modifier = Modifier
            .padding(end = 8.dp)
            .size(height = 44.dp, width = 4.dp)
            .clip(RoundedCornerShape(10.dp))
            .background(Color.Gray)
        )
        Image(
            painter = rememberGlidePainter(
                request = card.imageURL ?: "",
                shouldRefetchOnSizeChange = { _, _ -> false },
            ),
            contentDescription = stringResource(R.string.Contacts_Avatar),
            modifier = Modifier
                .size(48.dp)
                .clip(CircleShape),
            contentScale = ContentScale.Crop,
        )
        Text(
            text = card.familyName.uppercase(Locale.ROOT),
            fontSize = 18.sp,
            maxLines = 1,
            style = MaterialTheme.typography.body1,
            fontWeight = FontWeight.Bold,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(start = 12.dp, end = 5.dp)
        )
        Text(
            text = card.givenName.toTitleCase(),
            fontSize = 18.sp,
            maxLines = 1,
            style = MaterialTheme.typography.body1,
            overflow = TextOverflow.Ellipsis,
        )
    }
    Divider(startIndent = 12.dp)
}

@Composable
private fun ContactUserRow(user: ContactUser, navController: NavController) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .clickable {
                navController.currentBackStackEntry?.arguments = Bundle()
                navController.currentBackStackEntry?.arguments?.putParcelable("user", user)
                navController.navigate("user_details")
            }
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        Box(modifier = Modifier
            .padding(end = 8.dp)
            .size(height = 44.dp, width = 4.dp)
            .clip(RoundedCornerShape(10.dp))
            .background(color = Blue)
        )
        Image(
            painter = rememberGlidePainter(
                request = user.avatarURL ?: "",
                shouldRefetchOnSizeChange = { _, _ -> false },
            ),
            contentDescription = stringResource(R.string.Contacts_Avatar),
            modifier = Modifier
                .size(48.dp)
                .clip(CircleShape),
            contentScale = ContentScale.Crop,
        )
        Text(
            text = user.familyName.uppercase(Locale.ROOT),
            fontSize = 18.sp,
            maxLines = 1,
            style = MaterialTheme.typography.body1,
            fontWeight = FontWeight.Bold,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.padding(start = 12.dp, end = 5.dp)
        )
        Text(
            text = user.givenName.toTitleCase(),
            fontSize = 18.sp,
            maxLines = 1,
            style = MaterialTheme.typography.body1,
            overflow = TextOverflow.Ellipsis,
        )
    }
    Divider(startIndent = 12.dp)
}

@Preview
@Composable
fun ContactUserRowPreview() {
    NotebookTheme {
        ContactUserRow(
            user = ContactUser(
                id = 0,
                prefix = null,
                givenName = "Antoine",
                middleName = null,
                familyName = "DAUGUET",
                previousFamilyName = null,
                suffix = null,
                avatarURL = null,
                phoneNumbers = listOf(),
                emails = listOf(),
                addresses = listOf(),
            ),
            navController = rememberNavController(),
        )
    }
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
            navController = rememberNavController(),
            onClickAdd = {}
        )
    }
}
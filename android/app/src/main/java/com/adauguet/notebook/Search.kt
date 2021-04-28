package com.adauguet.notebook

import android.util.Log
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.outlined.Close
import androidx.compose.runtime.Composable
import androidx.compose.ui.tooling.preview.Preview
import com.adauguet.notebook.ui.theme.NotebookTheme
import androidx.compose.runtime.*
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.ViewModel
import com.adauguet.notebook.domain.SearchResult
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load
import kotlinx.coroutines.channels.BroadcastChannel
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.asFlow
import kotlinx.coroutines.flow.debounce
import kotlinx.coroutines.flow.mapLatest
import androidx.lifecycle.*
import com.adauguet.notebook.ui.theme.Blue
import com.google.accompanist.glide.GlideImage
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.FlowPreview
import kotlinx.coroutines.launch
import java.net.URL
import kotlin.coroutines.resume
import kotlin.coroutines.suspendCoroutine

@ExperimentalCoroutinesApi
class SearchViewModel(val webService: WebService): ViewModel() {
    private val tag = "AddContactViewModel"

    private val _query: MutableLiveData<String> = MutableLiveData("")
    val query: LiveData<String> = _query

    private val queryChannel = BroadcastChannel<String>(Channel.CONFLATED)

    fun onQueryInput(query: String) {
        _query.value = query
        viewModelScope.launch {
            queryChannel.send(query)
        }
    }

    @FlowPreview
    val searchResult = queryChannel
        .asFlow()
        .debounce(500)
        .mapLatest { loadResult(it) }
        .asLiveData()

    private suspend fun loadResult(query: String): List<SearchResult> {
        return suspendCoroutine { continuation ->
            load(webService.api.search(query = query), failure = {
                Log.v(tag, "failure")
                continuation.resume(listOf())
            }, success = { results ->
                continuation.resume(results)
            })
        }
    }

    private fun refresh() {
        query.value?.let {
            viewModelScope.launch {
                queryChannel.send(it)
            }
        }
    }

    fun addContact(id: Int) {
        load(webService.api.createRequest(id = id), failure = {
            Log.v(tag, "could not create request")
        }, success = {
            refresh()
        })
    }

    fun cancelRequest(id: Int) {
        load(webService.api.cancelRequest(id = id), failure = {
            Log.v(tag, "could not cancel request")
        }, success = {
            refresh()
        })
    }

    fun acceptRequest(id: Int) {
        load(webService.api.acceptRequest(id = id), failure = {
            Log.v(tag, "could not accept request")
        }, success = {
            refresh()
        })
    }
}

@ExperimentalCoroutinesApi
@FlowPreview
@Composable
fun SearchView(viewModel: SearchViewModel) {
    val search by viewModel.query.observeAsState(initial = "")
    val results by viewModel.searchResult.observeAsState()

    Scaffold(topBar = { SimpleTopBar(title = stringResource(R.string.Search_AddContact)) }) {
        Column {
            Column(modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp)) {
                Text(stringResource(R.string.Search_SearchForPeople))
                VerticalSpacer(height = 8.dp)
                OutlinedTextField(
                    value = search,
                    label = { Text(stringResource(R.string.Search_Search)) },
                    onValueChange = { viewModel.onQueryInput(it) },
                    modifier = Modifier.fillMaxWidth(),
                    trailingIcon = {
                        if (search.isNotEmpty()) {
                            IconButton(onClick = {
                                viewModel.onQueryInput("")
                            }) {
                                Icon(Icons.Outlined.Close, contentDescription = stringResource(R.string.Search_Clear))
                            }
                        }
                    }
                )
            }
            results?.let { it ->
                if (it.isNotEmpty()) {
                    LazyColumn(modifier = Modifier.padding(bottom = 16.dp)) {
                        items(items = results ?: listOf(), itemContent = { result ->
                            when (result.state) {
                                is SearchResult.State.User ->
                                    UserRow(
                                        firstName = result.firstName,
                                        lastName = result.lastName,
                                        avatarURL = result.avatarURL,
                                        onClickAdd = { viewModel.addContact(id = result.id) }
                                    )
                                is SearchResult.State.Requested ->
                                    SentRequestRow(
                                        firstName = result.firstName,
                                        lastName = result.lastName,
                                        avatarURL = result.avatarURL,
                                        onClickCancel = { viewModel.cancelRequest(id = result.id) }
                                    )
                                is SearchResult.State.Requesting ->
                                    ReceivedRequestRow(
                                        firstName = result.firstName,
                                        lastName = result.lastName,
                                        avatarURL = result.avatarURL,
                                        onClickAccept = { viewModel.acceptRequest(id = result.id) }
                                    )
                                is SearchResult.State.Contact ->
                                    ContactRow(
                                        firstName = result.firstName,
                                        lastName = result.lastName,
                                        avatarURL = result.avatarURL
                                    )
                            }
                        })
                    }
                }
            }
        }
    }
}

@Composable
private fun UserRow(firstName: String, lastName: String, avatarURL: URL?, onClickAdd: () -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
        modifier = Modifier
            .padding(horizontal = 16.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            GlideImage(
                data = avatarURL ?: "",
                contentDescription = stringResource(R.string.Search_Avatar),
                error = {
                    Icon(
                        imageVector = Icons.Filled.AccountCircle,
                        contentDescription = stringResource(R.string.Search_Avatar),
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
                fontSize = 18.sp,
                text = "$lastName $firstName",
                modifier = Modifier.padding(start = 16.dp)
            )
        }
        TextButton(onClick = onClickAdd) {
            Text(stringResource(R.string.Search_Add))
        }
    }
    Divider(startIndent = 16.dp)
}

@Composable
private fun SentRequestRow(firstName: String, lastName: String, avatarURL: URL?, onClickCancel: () -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
        modifier = Modifier
            .padding(horizontal = 16.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            GlideImage(
                data = avatarURL ?: "",
                contentDescription = stringResource(R.string.Search_Avatar),
                error = {
                    Icon(
                        imageVector = Icons.Filled.AccountCircle,
                        contentDescription = stringResource(R.string.Search_Avatar),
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
            Column(modifier = Modifier.padding(start = 16.dp)) {
                Text(fontSize = 18.sp, text = "$lastName $firstName")
                Text(
                    text = stringResource(R.string.Search_RequestSent),
                    style = MaterialTheme.typography.caption
                )
            }
        }
        TextButton(onClick = onClickCancel) {
            Text(stringResource(R.string.Search_Cancel))
        }
    }
    Divider(startIndent = 16.dp)
}

@Composable
private fun ReceivedRequestRow(firstName: String, lastName: String, avatarURL: URL?, onClickAccept: () -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
        modifier = Modifier
            .padding(horizontal = 16.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            GlideImage(
                data = avatarURL ?: "",
                contentDescription = stringResource(R.string.Search_Avatar),
                error = {
                    Icon(
                        imageVector = Icons.Filled.AccountCircle,
                        contentDescription = stringResource(R.string.Search_Avatar),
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
            Column(modifier = Modifier.padding(start = 16.dp)) {
                Text(fontSize = 18.sp, text = "$firstName $lastName")
                Text(
                    text = stringResource(R.string.Search_RequestReceived),
                    style = MaterialTheme.typography.caption
                )
            }
        }
        TextButton(onClick = onClickAccept) {
            Text(stringResource(R.string.Search_Accept))
        }
    }
    Divider(startIndent = 16.dp)
}

@Composable
private fun ContactRow(firstName: String, lastName: String, avatarURL: URL?) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .padding(horizontal = 16.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        GlideImage(
            data = avatarURL ?: "",
            contentDescription = stringResource(R.string.Search_Avatar),
            error = {
                Icon(
                    imageVector = Icons.Filled.AccountCircle,
                    contentDescription = stringResource(R.string.Search_Avatar),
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
        Column(modifier = Modifier.padding(start = 16.dp)) {
            Text(fontSize = 18.sp, text = "$lastName $firstName")
            Text(stringResource(R.string.Search_ContactAdded), style = MaterialTheme.typography.caption)
        }
    }
    Divider(startIndent = 16.dp)
}

@FlowPreview
@ExperimentalCoroutinesApi
@Preview(showBackground = true, backgroundColor = 0xFFFFFFFF)
@Composable
fun AddContactPreview() {
    NotebookTheme {
        SearchView(
            viewModel = SearchViewModel(
                webService = WebService(
                    context = LocalContext.current
                )
            )
        )
    }
}
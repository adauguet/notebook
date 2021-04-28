package com.adauguet.notebook

import android.util.Log
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Done
import androidx.compose.material.icons.outlined.Cancel
import androidx.compose.material.icons.outlined.CheckCircle
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import com.adauguet.notebook.domain.ReceivedRequest
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load
import com.adauguet.notebook.ui.theme.Blue
import com.google.accompanist.glide.GlideImage
import java.text.DateFormat

class ReceivedRequestsViewModel(val webService: WebService): ViewModel() {
    private val tag = "ReceivedRequestsViewModel"

    private val _receivedRequests = MutableLiveData<List<ReceivedRequest>>()
    val receivedRequests: LiveData<List<ReceivedRequest>> = _receivedRequests

    init {
        webService.receivedRequests { receivedRequests ->
            _receivedRequests.value = receivedRequests
        }
    }

    fun acceptRequest(id: Int, index: Int) {
        load(webService.api.acceptRequest(id), failure = {
            Log.w(tag, "failed to accept request")
        }, success = {
            Log.v(tag, "did accept request")
        })
        _receivedRequests.value?.toMutableList()?.let { list ->
            list.removeAt(index)
            _receivedRequests.value = list
        }
    }

    fun ignoreRequest(id: Int, index: Int) {
        load(webService.api.ignoreRequest(id), failure = {
            Log.w(tag, "failed to ignore request")
        }, success = {
            Log.v(tag, "did ignore request")
        })
        _receivedRequests.value?.toMutableList()?.let { list ->
            list.removeAt(index)
            _receivedRequests.value = list
        }
    }
}

@Composable
fun ReceivedRequestsView(viewModel: ReceivedRequestsViewModel) {
    val receivedRequests by viewModel.receivedRequests.observeAsState()
    LazyColumn {
        itemsIndexed(items = receivedRequests ?: listOf(), itemContent = { index, receivedRequest ->
            ReceivedRequestRow(
                receivedRequest = receivedRequest,
                onClickIgnore = { viewModel.ignoreRequest(receivedRequest.id, index) },
                onClickAccept = { viewModel.acceptRequest(receivedRequest.id, index) }
            )
        })
    }
}

@Composable
fun ReceivedRequestRow(receivedRequest: ReceivedRequest, onClickIgnore: () -> Unit, onClickAccept: () -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            GlideImage(
                data = receivedRequest.avatarURL ?: "",
                contentDescription = stringResource(R.string.ReceivedRequests_Avatar),
                error = {
                    Icon(
                        imageVector = Icons.Filled.AccountCircle,
                        contentDescription = stringResource(R.string.ReceivedRequests_Avatar),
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
            Column(modifier = Modifier.padding(start = 12.dp)) {
                Row {
                    Text(
                        fontSize = 18.sp,
                        text = receivedRequest.lastName,
                        modifier = Modifier.padding(end = 5.dp)
                    )
                    Text(fontSize = 18.sp, text = receivedRequest.firstName)
                }
                Text(
                    fontSize = 14.sp,
                    text = DateFormat.getDateTimeInstance().format(receivedRequest.receivedAt),
                    color = Color.Gray
                )
            }
        }
        Row {
            IconButton(onClick = onClickIgnore) {
                Icon(Icons.Filled.Close, contentDescription = null, tint = Color.Gray)
            }
            IconButton(onClick = onClickAccept) {
                Icon(Icons.Filled.Done, contentDescription = null, tint = Blue)
            }
        }
    }
    Divider(startIndent = 12.dp)
}
package com.adauguet.notebook

import android.util.Log
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.Divider
import androidx.compose.material.Icon
import androidx.compose.material.IconButton
import androidx.compose.material.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Delete
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import com.adauguet.notebook.domain.SentRequest
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load
import com.google.accompanist.glide.rememberGlidePainter
import java.text.DateFormat
import java.util.*

class SentRequestsViewModel(val webService: WebService): ViewModel() {
    private val tag = "SentRequestsViewModel"
    private val _sentRequests = MutableLiveData<List<SentRequest>>()
    val sentRequests: LiveData<List<SentRequest>> = _sentRequests

    init {
        webService.sentRequests { sentRequests ->
            _sentRequests.value = sentRequests
        }
    }

    fun deleteRequest(id: Int, index: Int) {
        load(webService.api.cancelRequest(id), failure = {
            Log.w(tag, "failed to delete request")
        }, success = {
            Log.v(tag, "did delete request")
        })
        _sentRequests.value?.toMutableList()?.let { list ->
            list.removeAt(index)
            _sentRequests.value = list
        }
    }
}

@Composable
fun SentRequestsView(viewModel: SentRequestsViewModel) {
    val sentRequests by viewModel.sentRequests.observeAsState()

    LazyColumn {
        itemsIndexed(items = sentRequests ?: listOf(), itemContent = { index, sentRequest ->
            SentRequestRow(
                sentRequest = sentRequest,
                onClickDelete = { viewModel.deleteRequest(sentRequest.id, index) }
            )
        })
    }
}

@Composable
fun SentRequestRow(sentRequest: SentRequest, onClickDelete : () -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Image(
                painter = rememberGlidePainter(
                    request = sentRequest.avatarURL ?: "",
                    shouldRefetchOnSizeChange = { _, _ -> false },
                ),
                contentDescription = stringResource(R.string.SentRequests_Avatar),
                modifier = Modifier
                    .size(48.dp)
                    .clip(CircleShape),
                contentScale = ContentScale.Crop,
            )
            Column(modifier = Modifier.padding(start = 12.dp)) {
                Row {
                    Text(
                        fontSize = 18.sp ,
                        text = sentRequest.familyName.uppercase(Locale.ROOT),
                        modifier = Modifier.padding(end = 5.dp)
                    )
                    Text(fontSize = 18.sp, text = sentRequest.givenName.toTitleCase())
                }
                Text(
                    fontSize = 14.sp,
                    text = DateFormat.getDateTimeInstance().format(sentRequest.sentAt),
                    color = Color.Gray
                )
            }
        }
        IconButton(onClick = onClickDelete) {
            Icon(Icons.Filled.Delete, contentDescription = null, tint = Color.Gray)
        }
    }
    Divider(startIndent = 12.dp)
}
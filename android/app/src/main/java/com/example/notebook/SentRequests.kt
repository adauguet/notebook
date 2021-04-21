package com.example.notebook

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.Divider
import androidx.compose.material.Icon
import androidx.compose.material.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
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
import com.example.notebook.domain.SentRequest
import com.example.notebook.networking.WebService
import com.example.notebook.ui.theme.Blue
import com.google.accompanist.glide.GlideImage
import java.text.DateFormat

class SentRequestsViewModel(webService: WebService): ViewModel() {
    private val _sentRequests = MutableLiveData<List<SentRequest>>()
    val sentRequests: LiveData<List<SentRequest>> = _sentRequests

    init {
        webService.sentRequests { sentRequests ->
            _sentRequests.value = sentRequests
        }
    }
}

@Composable
fun SentRequestsView(viewModel: SentRequestsViewModel) {
    val sentRequests by viewModel.sentRequests.observeAsState()

    LazyColumn {
        items(items = sentRequests ?: listOf(), itemContent = { sentRequest ->
            SentRequestRow(sentRequest)
        })
    }
}

@Composable
fun SentRequestRow(sentRequest: SentRequest) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .fillMaxWidth()
    ) {
        GlideImage(
            data = sentRequest.avatarURL!!,
            contentDescription = stringResource(R.string.SentRequests_Avatar),
            error = {
                Icon(
                    imageVector = Icons.Filled.AccountCircle,
                    contentDescription = stringResource(R.string.SentRequests_Avatar),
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
                    fontSize = 18.sp ,
                    text = sentRequest.lastName,
                    modifier = Modifier.padding(end = 5.dp)
                )
                Text(fontSize = 18.sp, text = sentRequest.firstName)
            }
            Text(
                fontSize = 14.sp,
                text = DateFormat.getDateTimeInstance().format(sentRequest.sentAt),
                color = Color.Gray
            )
        }
    }
    Divider(startIndent = 12.dp)
}
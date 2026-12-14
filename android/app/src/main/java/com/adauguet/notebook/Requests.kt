package com.adauguet.notebook

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.height
import androidx.compose.material.Scaffold
import androidx.compose.material.Tab
import androidx.compose.material.TabRow
import androidx.compose.material.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.adauguet.notebook.networking.WebService

enum class RequestTab(val title: Int) {
    ReceivedRequests(title = R.string.Requests_Received),
    SentRequests(title = R.string.Requests_Sent),
}

@Composable
fun RequestsView(webService: WebService) {
    Scaffold(topBar = { SimpleTopBar(title = stringResource(R.string.Requests_Requests)) }) {
        Column {
            var currentIndex: Int by remember { mutableStateOf(0) }
            TabRow(selectedTabIndex = currentIndex, modifier = Modifier.height(48.dp)) {
                RequestTab.values().forEachIndexed { index, tab ->
                    Tab(
                        selected = currentIndex == index,
                        onClick = { currentIndex = index }
                    ) {
                        Text(stringResource(tab.title))
                    }
                }
            }
            when (currentIndex) {
                0 ->
                    ReceivedRequestsView(viewModel = ReceivedRequestsViewModel(webService = webService))
                1 ->
                    SentRequestsView(viewModel = SentRequestsViewModel(webService = webService))
            }
        }
    }
}
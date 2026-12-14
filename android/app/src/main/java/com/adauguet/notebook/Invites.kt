package com.adauguet.notebook

import android.util.Log
import androidx.compose.foundation.layout.*
import androidx.compose.material.Button
import androidx.compose.material.OutlinedTextField
import androidx.compose.material.Scaffold
import androidx.compose.material.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import com.adauguet.notebook.domain.Email
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.ui.theme.Green

class InvitesViewModel(val webService: WebService) : ViewModel() {
    private val tag = "InvitesViewModel"

    enum class State {
        Idle, Loading, Success, EmailError, NetworkError
    }

    private val _state: MutableLiveData<State> = MutableLiveData(State.Idle)
    val state: LiveData<State> = _state

    private val _email: MutableLiveData<String> = MutableLiveData("")
    val email: LiveData<String> = _email

    fun onEmailChanged(email: String) {
        _email.value = email
        _state.value = State.Idle
    }

    fun onClickInvite() {
        _state.value = State.Loading
        email.value?.let { string ->
            try {
                webService.invite(Email(string = string), {
                    _state.value = State.Success
                    _email.value = ""
                }) {
                    _state.value = State.NetworkError
                }
            } catch (e: Throwable) {
                _state.value = State.EmailError
                Log.e(tag, e.toString())
            }
        }
    }
}

@Composable
fun InvitesView(viewModel: InvitesViewModel = InvitesViewModel(webService = WebService(context = LocalContext.current))) {
    val email: String by viewModel.email.observeAsState("")
    val state: InvitesViewModel.State by viewModel.state.observeAsState(initial = InvitesViewModel.State.Idle)

    Scaffold(topBar = { SimpleTopBar(title = stringResource(R.string.Invites_Invites)) }) {
        Column(
            modifier = Modifier.padding(all = 24.dp),
        ) {
            Text(stringResource(R.string.Invites_ToInviteSomeone))
            Spacer(modifier = Modifier.height(24.dp))
            OutlinedTextField(
                value = email,
                onValueChange = { viewModel.onEmailChanged(it) },
                label = { Text(stringResource(R.string.Invites_Email)) },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
                isError = state == InvitesViewModel.State.EmailError
            )
            Spacer(modifier = Modifier.height(24.dp))
            if (state == InvitesViewModel.State.NetworkError) {
                Text(text = stringResource(R.string.Invites_ANetworkErrorOccurred), color = Color.Red)
                Spacer(modifier = Modifier.height(24.dp))
            } else if (state == InvitesViewModel.State.Success) {
                Text(text = stringResource(R.string.Invites_InviteSentSuccessfully), color = Green)
                Spacer(modifier = Modifier.height(24.dp))
            }
            Button(
                onClick = { viewModel.onClickInvite() },
                modifier = Modifier.align(alignment = Alignment.End)
            ) {
                Text(stringResource(R.string.Invites_Invite))
            }
        }
    }
}

@Preview(showBackground = true, backgroundColor = 0xFFFFFFFF)
@Composable
fun InvitesPreview() {
    InvitesView()
}
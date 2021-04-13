package com.example.notebook

import android.util.Log
import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Done
import androidx.compose.material.icons.filled.Edit
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import com.example.notebook.domain.Address
import com.example.notebook.domain.User
import com.example.notebook.networking.WebService

class DetailsViewModel(val webService: WebService): ViewModel() {
    private val tag = "DetailsViewModel"

    enum class EditState {
        Idle, Edit
    }

    private val _user = MutableLiveData<User>()
    val user: LiveData<User> = _user

    private val _state: MutableLiveData<EditState> = MutableLiveData(EditState.Idle)
    val state: LiveData<EditState> = _state

    init {
        webService.getUser { user ->
            _user.value = user
        }
    }

    fun onClickEdit() {
        _state.value = EditState.Edit
    }

    fun onClickDone() {
        _user.value?.let { user ->
            webService.putUser(user) {
                Log.v(tag, "did put user")
            }
        }
        _state.value = EditState.Idle
    }

    fun onFirstNameInput(firstName: String) {
        _user.value?.firstName = firstName
    }

    fun onLastNameInput(lastName: String) {
        _user.value?.lastName = lastName
    }

    fun onPhoneNumberInput(index: Int, phoneNumber: String) {
        _user.value?.phoneNumbers?.set(index, phoneNumber)
    }

    fun deletePhoneNumber(index: Int) {
        _user.value?.phoneNumbers?.removeAt(index)
    }

    fun addPhoneNumber() {
        _user.value?.phoneNumbers?.add("")
    }

    fun onEmailInput(index: Int, email: String) {
        _user.value?.emails?.set(index, email)
    }

    fun deleteEmail(index: Int) {
        _user.value?.emails?.removeAt(index)
    }

    fun addEmail() {
        _user.value?.emails?.add("")
    }

    fun onStreetInput(index: Int, street: String) {
        _user.value?.addresses?.get(index)?.street = street
    }

    fun onStreetLine2Input(index: Int, streetLine2: String) {
        _user.value?.addresses?.get(index)?.streetLine2 = streetLine2
    }

    fun onPostalCodeInput(index: Int, postalCode: String) {
        _user.value?.addresses?.get(index)?.postalCode = postalCode
    }

    fun onCityInput(index: Int, city: String) {
        _user.value?.addresses?.get(index)?.city = city
    }

    fun onCountryInput(index: Int, country: String) {
        _user.value?.addresses?.get(index)?.country = country
    }

    fun deleteAddress(index: Int) {
        _user.value?.addresses?.removeAt(index)
    }

    fun addAddress() {
        _user.value?.addresses?.add(Address.empty)
    }
}

@Composable
fun Details(viewModel: DetailsViewModel) {
    val user by viewModel.user.observeAsState()
    val state by viewModel.state.observeAsState(initial = DetailsViewModel.EditState.Idle)
    Scaffold(
        topBar = { DetailsTopBar(
            state = state,
            onClickEdit = { viewModel.onClickEdit() },
            onClickDone = { viewModel.onClickDone() }
        )},
    ) { innerPadding ->
        Box(modifier = Modifier.padding(innerPadding)) {
            user?.let {
                when (state) {
                    DetailsViewModel.EditState.Idle ->
                        UserDetails(user = it)
                    DetailsViewModel.EditState.Edit ->
                        EditView(
                            user = it,
                            onFirstNameInput = { string -> viewModel.onFirstNameInput(string) },
                            onLastNameInput = { string -> viewModel.onLastNameInput(string) },
                            onEmailInput = { index, string -> viewModel.onEmailInput(index, string) },
                            onClickDeleteEmail = { index -> viewModel.deleteEmail(index) },
                            onClickAddEmail = { viewModel.addEmail() },
                            onPhoneNumberInput = { index, phoneNumber -> viewModel.onPhoneNumberInput(index, phoneNumber) },
                            onClickDeletePhoneNumber = { index -> viewModel.deletePhoneNumber(index) },
                            onClickAddPhoneNumber = { viewModel.addPhoneNumber() },
                            onStreetInput = { index, street -> viewModel.onStreetInput(index, street) },
                            onStreetLine2Input = { index, streetLine2 -> viewModel.onStreetLine2Input(index, streetLine2) },
                            onPostalCodeInput = { index, postalCode -> viewModel.onPostalCodeInput(index, postalCode) },
                            onCityInput = { index, city -> viewModel.onCityInput(index, city) },
                            onCountryInput = { index, country -> viewModel.onCountryInput(index, country) },
                            onClickDeleteAddress = { index -> viewModel.deleteAddress(index) },
                            onClickAddAddress = { viewModel.addAddress() },
                    )
                }
            } ?: run {
                Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                    Text("Loading...")
                }
            }
        }
    }
}

@Composable
fun UserDetails(user: User) {
    Column(modifier = Modifier
        .padding(16.dp)
        .verticalScroll(ScrollState(0))) {
        Text(
            text = "${user.firstName} ${user.lastName}",
            style = MaterialTheme.typography.h5,
            modifier = Modifier.padding(8.dp)
        )
        user.phoneNumbers.forEach { phoneNumber ->
            Card(elevation = 3.dp, modifier = Modifier
                .fillMaxWidth()
                .padding(8.dp)) {
                Text(modifier = Modifier.padding(16.dp), text = phoneNumber)
            }
        }
        user.emails.forEach { email ->
            Card(elevation = 3.dp, modifier = Modifier
                .fillMaxWidth()
                .padding(8.dp)) {
                Text(modifier = Modifier.padding(16.dp), text = email)
            }
        }
        user.addresses.forEach { address ->
            Card(elevation = 3.dp, modifier = Modifier
                .fillMaxWidth()
                .padding(8.dp)) {
                Column(modifier = Modifier.padding(16.dp)) {
                    if (address.street.isNotEmpty()) {
                        Text(address.street)
                    }
                    if (address.streetLine2.isNotEmpty()) {
                        Text(address.streetLine2)
                    }
                    Text("${address.postalCode} ${address.city}")
                    if (address.country.isNotEmpty()) {
                        Text(address.country)
                    }
                }
            }
        }
    }
}

@Composable
fun DetailsTopBar(state: DetailsViewModel.EditState, onClickEdit: () -> Unit, onClickDone: () -> Unit) {
    TopAppBar(
        title = {
            Text(
                text = "My details",
                fontSize = 32.sp,
            )},
        actions = {
            when (state) {
                DetailsViewModel.EditState.Idle ->
                    IconButton(onClick = onClickEdit) {
                        Icon(Icons.Filled.Edit, contentDescription = "Edit")
                    }
                DetailsViewModel.EditState.Edit ->
                    IconButton(onClick = onClickDone) {
                        Icon(Icons.Filled.Done, contentDescription = "Done")
                    }
            }
        },
    )
}

@Composable
fun EditView(
    user: User,
    onFirstNameInput: (String) -> Unit,
    onLastNameInput: (String) -> Unit,
    onEmailInput: (Int, String) -> Unit,
    onClickDeleteEmail: (Int) -> Unit,
    onClickAddEmail: () -> Unit,
    onPhoneNumberInput: (Int, String) -> Unit,
    onClickDeletePhoneNumber: (Int) -> Unit,
    onClickAddPhoneNumber: () -> Unit,
    onStreetInput: (Int, String) -> Unit,
    onStreetLine2Input: (Int, String) -> Unit,
    onPostalCodeInput: (Int, String) -> Unit,
    onCityInput: (Int, String) -> Unit,
    onCountryInput: (Int, String) -> Unit,
    onClickDeleteAddress: (Int) -> Unit,
    onClickAddAddress: () -> Unit,
) {
    Column(modifier = Modifier
        .fillMaxWidth()
        .verticalScroll(ScrollState(0))
        .padding(12.dp)) {
        Column(modifier = Modifier
            .fillMaxWidth()
            .padding(12.dp)) {
            TextField(
                value = user.firstName,
                singleLine = true,
                keyboardOptions = KeyboardOptions(autoCorrect = false),
                modifier = Modifier.fillMaxWidth(),
                onValueChange = onFirstNameInput
            )
            Spacer(modifier = Modifier.height(5.dp))
            TextField(
                value = user.lastName,
                singleLine = true,
                keyboardOptions = KeyboardOptions(autoCorrect = false),
                modifier = Modifier.fillMaxWidth(),
                onValueChange = onLastNameInput
            )
        }
        Column(modifier = Modifier
            .fillMaxWidth()
            .padding(12.dp)) {
            user.emails.forEachIndexed { index, email ->
                TextField(
                    value = email,
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                    keyboardOptions = KeyboardOptions(
                        autoCorrect = false,
                        keyboardType = KeyboardType.Email,
                    ),
                    trailingIcon = { IconButton(onClick = { onClickDeleteEmail(index) }) {
                        Icon(Icons.Filled.Delete, contentDescription = null)
                    }},
                    onValueChange = { string -> onEmailInput(index, string) }
                )
                Spacer(modifier = Modifier.height(5.dp))
            }
            TextButton(onClick = onClickAddEmail) {
                Text("Add email")
            }
        }
        Column(modifier = Modifier
            .fillMaxWidth()
            .padding(12.dp)) {
            user.phoneNumbers.forEachIndexed { index, phoneNumber ->
                TextField(
                    value = phoneNumber,
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                    keyboardOptions = KeyboardOptions(
                        autoCorrect = false,
                        keyboardType = KeyboardType.Phone
                    ),
                    trailingIcon = { IconButton(onClick = { onClickDeletePhoneNumber(index) }) {
                        Icon(Icons.Filled.Delete, contentDescription = null)
                    }},
                    onValueChange = { string -> onPhoneNumberInput(index, string) })
                Spacer(modifier = Modifier.height(5.dp))
            }
            TextButton(onClick = onClickAddPhoneNumber) {
                Text("Add phone number")
            }
        }
        Column(modifier = Modifier
            .fillMaxWidth()
            .padding(12.dp)) {
            user.addresses.forEachIndexed { index, address ->
                Column(modifier = Modifier
                    //.padding(vertical = 12.dp)
                    .fillMaxWidth()) {
                    Row(
                        horizontalArrangement = Arrangement.End,
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        IconButton(onClick = { onClickDeleteAddress(index) }) {
                            Icon(Icons.Filled.Delete, contentDescription = null)
                        }
                    }
                    TextField(
                        value = address.street,
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(autoCorrect = false),
                        modifier = Modifier.fillMaxWidth(),
                        onValueChange = { string -> onStreetInput(index, string) }
                    )
                    Spacer(modifier = Modifier.height(2.dp))
                    TextField(
                        value = address.streetLine2,
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(autoCorrect = false),
                        modifier = Modifier.fillMaxWidth(),
                        onValueChange = { string -> onStreetLine2Input(index, string) }
                    )
                    Spacer(modifier = Modifier.height(2.dp))
                    Row(horizontalArrangement = Arrangement.SpaceEvenly, modifier = Modifier.fillMaxWidth()) {
                        TextField(
                            value = address.postalCode,
                            singleLine = true,
                            keyboardOptions = KeyboardOptions(autoCorrect = false),
                            modifier = Modifier.weight(1f),
                            onValueChange = { string -> onPostalCodeInput(index, string) }
                        )
                        Spacer(modifier = Modifier.width(2.dp))
                        TextField(
                            value = address.city,
                            singleLine = true,
                            keyboardOptions = KeyboardOptions(autoCorrect = false),
                            modifier = Modifier.weight(3f),
                            onValueChange = { string -> onCityInput(index, string) }
                        )
                    }
                    Spacer(modifier = Modifier.height(2.dp))
                    TextField(
                        value = address.country,
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(autoCorrect = false),
                        modifier = Modifier.fillMaxWidth(),
                        onValueChange = { string -> onCountryInput(index, string) }
                    )
                }
                Spacer(modifier = Modifier.height(5.dp))
            }
            TextButton(onClick = onClickAddAddress) {
                Text("Add address")
            }
        }
    }
}

@Preview(showBackground = true)
@Composable
fun DetailsViewPreview() {
    UserDetails(
        user = User(
            id = 1,
            firstName = "Antoine",
            lastName = "DAUGUET",
            avatarURL = null,
            emails = mutableListOf("person19@example.com"),
            phoneNumbers = mutableListOf("06 00 00 00 03"),
            addresses = mutableListOf(Address(
                street = "1 rue de la Paix",
                streetLine2 = "",
                postalCode = "75002",
                city = "PARIS",
                country = "FRANCE")
            )
        )
    )
}

@Preview(showBackground = true)
@Composable
fun EditDetailsPreview() {
    EditView(user = User(
        id = 1,
        firstName = "Antoine",
        lastName = "DAUGUET",
        avatarURL = null,
        emails = mutableListOf("person19@example.com"),
        phoneNumbers = mutableListOf("06 00 00 00 03"),
        addresses = mutableListOf(Address(
            street = "1 rue de la Paix",
            streetLine2 = "",
            postalCode = "75002",
            city = "PARIS",
            country = "FRANCE")
        )
    ), {}, {}, { _, _ -> }, {}, {}, { _, _ -> }, {}, {}, { _, _ -> }, { _, _ -> }, { _, _ -> }, { _, _ -> }, { _, _ -> }, {}, {} )
}
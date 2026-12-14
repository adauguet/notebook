package com.adauguet.notebook

import android.os.Bundle
import android.util.Log
import androidx.compose.foundation.layout.*
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Contacts
import androidx.compose.material.icons.outlined.Mail
import androidx.compose.material.icons.outlined.Notifications
import androidx.compose.material.icons.outlined.Person
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.sp
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.*
import com.adauguet.notebook.domain.ContactCard
import com.adauguet.notebook.domain.ContactUser
import com.adauguet.notebook.networking.WebService
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.FlowPreview

sealed class Tab(val route: String, val title: Int, val icon: ImageVector) {
    object Contacts : Tab("contacts", title = R.string.Home_Contacts, icon = Icons.Filled.Contacts)
    object Requests: Tab("requests", title = R.string.Home_Requests, icon = Icons.Outlined.Notifications)
    object Invites : Tab("invites", title = R.string.Home_Invites, icon = Icons.Outlined.Mail)
    object Account : Tab("account", title = R.string.Home_Account, icon = Icons.Outlined.Person)

    companion object {
        fun all(): List<Tab> {
            return listOf(Contacts, Requests, Invites, Account)
        }
    }
}

@FlowPreview
@ExperimentalCoroutinesApi
@Composable
fun HomeView(rootNavHostController: NavHostController, didGrantWriteContactsPermission: () -> Unit) {
    val navHostController = rememberNavController()
    val webService = WebService(context = LocalContext.current)
    val onClickLogOut = { rootNavHostController.navigate("main") {
        popUpTo("home") { inclusive = true }
    }}
    val onClickDetails = { navHostController.navigate("details") }

    Scaffold(
        bottomBar = { BottomBar(navHostController) }
    ) { innerPadding ->
        Box(modifier = Modifier.padding(innerPadding)) {
            NavHost(navController = navHostController, startDestination = Tab.Contacts.route) {
                composable(Tab.Contacts.route) {
                    ContactsView(
                        viewModel = ContactsViewModel(webService),
                        navController = navHostController,
                        onClickAdd = { navHostController.navigate("add-contact") }
                    )
                }
                composable(Tab.Requests.route) { RequestsView(webService) }
                composable(Tab.Invites.route) { InvitesView(InvitesViewModel(webService)) }
                composable(Tab.Account.route) {
                    AccountView(viewModel = AccountViewModel(
                        webService = webService,
                        onClickLogOut = onClickLogOut,
                        onClickDetails = onClickDetails,
                    ), didGrantReadWriteContactsPermission = didGrantWriteContactsPermission)
                }
                composable("details") {
                    DetailsView(viewModel = DetailsViewModel(webService = webService))
                }
                composable("add-contact") {
                    SearchView(viewModel = SearchViewModel(webService = webService))
                }
                composable("user_details") {
                    navHostController.previousBackStackEntry?.arguments?.getParcelable<ContactUser>("user")?.let { user ->
                        ContactUserView(user = user)
                    }
                }
                composable("card_details") {
                    navHostController.previousBackStackEntry?.arguments?.getParcelable<ContactCard>("card")?.let { card ->
                        ContactCardView(card = card)
                    }
                }
            }
        }
    }
}

@Composable
fun SimpleTopBar(title: String) {
    TopAppBar(title = { Text(text = title, fontSize = 24.sp) })
}

@Composable
private fun BottomBar(navHostController: NavHostController) {
    BottomNavigation {
        val navBackStackEntry by navHostController.currentBackStackEntryAsState()
        val currentRoute = navBackStackEntry?.destination?.route
        Tab.all().forEach { tab ->
            BottomNavigationItem(
                icon = { Icon(tab.icon, contentDescription = null) },
                label = { Text(stringResource(tab.title)) },
                selected = currentRoute == tab.route,
                onClick = {
                    navHostController.navigate(tab.route) {
                        // Pop up to the start destination of the graph to
                        // avoid building up a large stack of destinations
                        // on the back stack as users select items
                        popUpTo(navHostController.graph.startDestinationId)
                        // Avoid multiple copies of the same destination when
                        // reselecting the same item
                        launchSingleTop = true
                    }
                }
            )
        }
    }
}
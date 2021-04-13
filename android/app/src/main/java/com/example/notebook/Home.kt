package com.example.notebook

import android.telecom.Call
import android.util.Log
import androidx.compose.foundation.layout.*
import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Contacts
import androidx.compose.material.icons.filled.Done
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.outlined.Mail
import androidx.compose.material.icons.outlined.Notifications
import androidx.compose.material.icons.outlined.Person
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.livedata.observeAsState
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import androidx.navigation.NavHostController
import androidx.navigation.compose.*
import com.example.notebook.networking.WebService

sealed class Tab(val route: String, val title: String, val icon: ImageVector) {
    object Contacts : Tab("contacts", title = "Contacts", icon = Icons.Filled.Contacts)
    object Requests: Tab("requests", title = "Requests", icon = Icons.Outlined.Notifications)
    object Invites : Tab("invites", title = "Invites", icon = Icons.Outlined.Mail)
    object Account : Tab("account", title = "Account", icon = Icons.Outlined.Person)

    companion object {
        fun all(): List<Tab> {
            return listOf(Contacts, Requests, Invites, Account)
        }
    }
}

@Composable
fun Home(rootNavHostController: NavHostController) {
    val navHostController = rememberNavController()
    val webService = WebService(context = LocalContext.current)
    val onClickLogOut = { rootNavHostController.navigate("main") {
        popUpTo("home") { inclusive = true }
    }}
    val onClickDetails = { navHostController.navigate("details") }

    Scaffold(
//        topBar = { TopBar(navHostController) },
        bottomBar = { BottomBar(navHostController) }
    ) { innerPadding ->
        Box(modifier = Modifier.padding(innerPadding)) {
            NavHost(navController = navHostController, startDestination = Tab.Contacts.route) {
                composable(Tab.Contacts.route) {
                    Contacts(viewModel = ContactsViewModel(webService))
                }
                composable(Tab.Requests.route) { Requests(webService) }
                composable(Tab.Invites.route) { Invites(InvitesViewModel(webService)) }
                composable(Tab.Account.route) {
                    Account(viewModel = AccountViewModel(
                        onClickLogOut = onClickLogOut,
                        onClickDetails = onClickDetails,
                    ))
                }
                composable("details") {
                    Details(viewModel = DetailsViewModel(webService))
                }
            }
        }
    }
}

//@Composable
//private fun TopBar(navHostController: NavHostController) {
//    val navBackStackEntry by navHostController.currentBackStackEntryAsState()
//    when (navBackStackEntry?.arguments?.getString(KEY_ROUTE)) {
//        Tab.Contacts.route -> SimpleTopBar("Contacts")
//        Tab.Requests.route -> SimpleTopBar("Requests")
//        Tab.Invites.route -> SimpleTopBar("Invites")
//        Tab.Account.route -> SimpleTopBar("Account")
//        "details" -> DetailsTopBar()
//    }
//}

@Composable
fun SimpleTopBar(title: String) {
    TopAppBar(title = { Text(text = title, fontSize = 28.sp, fontWeight = FontWeight.Light) })
}

@Composable
private fun BottomBar(navHostController: NavHostController) {
    BottomNavigation {
        val navBackStackEntry by navHostController.currentBackStackEntryAsState()
        val currentRoute = navBackStackEntry?.arguments?.getString(KEY_ROUTE)
        Tab.all().forEach { tab ->
            BottomNavigationItem(
                icon = { Icon(tab.icon, contentDescription = null) },
                label = { Text(tab.title) },
                selected = currentRoute == tab.route,
                onClick = {
                    navHostController.navigate(tab.route) {
                        // Pop up to the start destination of the graph to
                        // avoid building up a large stack of destinations
                        // on the back stack as users select items
                        popUpTo = navHostController.graph.startDestination
                        // Avoid multiple copies of the same destination when
                        // reselecting the same item
                        launchSingleTop = true
                    }
                }
            )
        }
    }
}
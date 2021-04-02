package com.example.notebook

import androidx.compose.material.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Contacts
import androidx.compose.material.icons.outlined.Mail
import androidx.compose.material.icons.outlined.Notifications
import androidx.compose.material.icons.outlined.Person
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.navigation.NavHostController
import androidx.navigation.compose.*
import com.example.notebook.networking.Service

sealed class Tab(val route: String, val title: String, val icon: ImageVector) {
    object Contacts : Tab("contacts", title = "Contacts", icon = Icons.Filled.Contacts)
    object Requests : Tab("requests", title = "Requests", icon = Icons.Outlined.Notifications)
    object Invites : Tab("invites", title = "Invites", icon = Icons.Outlined.Mail)
    object Account : Tab("account", title = "Account", icon = Icons.Outlined.Person)
}

@Composable
fun Home() {
    val navController = rememberNavController()
    val service = Service(context = LocalContext.current)
    Scaffold(
        topBar = { TopBar(navController) },
        bottomBar = { BottomBar(navController) }) {
        NavHost(navController = navController, startDestination = Tab.Contacts.route) {
            composable(Tab.Contacts.route) { Contacts(viewModel = ContactsViewModel(service = service)) }
            composable(Tab.Requests.route) { Requests() }
            composable(Tab.Invites.route) { Invites() }
            composable(Tab.Account.route) { Account() }
        }
    }
}

@Composable
private fun BottomBar(navHostController: NavHostController) {
    BottomNavigation {
        val navBackStackEntry by navHostController.currentBackStackEntryAsState()
        val currentRoute = navBackStackEntry?.arguments?.getString(KEY_ROUTE)
        listOf(
            Tab.Contacts,
            Tab.Requests,
            Tab.Invites,
            Tab.Account,
        ).forEach { tab ->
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

@Composable
private fun TopBar(navControler: NavHostController) {
    TopAppBar(title = { Text("Contacts") } )
}
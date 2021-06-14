package com.adauguet.notebook

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.util.Log
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.Icon
import androidx.compose.material.MaterialTheme
import androidx.compose.material.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.adauguet.notebook.domain.ContactCard
import com.adauguet.notebook.ui.theme.Blue
import com.google.accompanist.glide.rememberGlidePainter
import com.google.accompanist.imageloading.ImageLoadState
import java.util.*

@Composable
fun ContactCardView(card: ContactCard) {
    val context = LocalContext.current
    val scrollState = rememberScrollState()

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(scrollState)
    ) {
        Row(
            horizontalArrangement = Arrangement.Center,
            modifier = Modifier.fillMaxWidth()
        ) {
            val painter = rememberGlidePainter(request = card.imageURL)
            Box {
                Image(
                    painter = painter,
                    contentDescription = "",
                    modifier = Modifier
                        .padding(12.dp)
                        .size(200.dp)
                        .clip(CircleShape),
                    contentScale = ContentScale.Crop,
                )
                when (painter.loadState) {
                    is ImageLoadState.Error -> {
                        Icon(
                            imageVector = Icons.Filled.AccountCircle,
                            contentDescription = stringResource(R.string.Contacts_Avatar),
                            tint = Color.LightGray,
                            modifier = Modifier
                                .size(96.dp)
                                .background(Blue)
                        )
                    }
                    else ->
                        Unit
                }
            }
        }
        Row(
            horizontalArrangement = Arrangement.Center,
            modifier = Modifier.fillMaxWidth()
        ) {
            Text(
                text = "${card.givenName.toTitleCase()} ${card.familyName.uppercase(Locale.ROOT)}",
                fontWeight = FontWeight.Bold,
                fontSize = 32.sp,
            )
        }
        Column(modifier = Modifier.padding(32.dp)) {
            card.phoneNumbers.forEach { phoneNumber ->
                Column(modifier = Modifier.padding(vertical = 8.dp)) {
                    Text(stringResource(R.string.ContactDetails_PhoneNumber), style = MaterialTheme.typography.caption)
                    Text(
                        text = phoneNumber,
                        style = MaterialTheme.typography.body1,
                        fontWeight = FontWeight.SemiBold,
                        color = Blue,
                        modifier = Modifier.clickable {
                            try {
                                context.startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:$phoneNumber")))
                            } catch (activityException: ActivityNotFoundException) {
                                Log.e("Calling a Phone Number", "Call failed", activityException)
                            }
                        }
                    )
                }
            }
            card.emails.forEach { email ->
                Column(modifier = Modifier.padding(vertical = 8.dp)) {
                    Text(stringResource(R.string.ContactDetails_Email), style = MaterialTheme.typography.caption)
                    Text(
                        text = email,
                        style = MaterialTheme.typography.body1,
                        fontWeight = FontWeight.SemiBold,
                        color = Blue,
                        modifier = Modifier.clickable {
                            val intent = Intent(Intent.ACTION_SENDTO)
                            intent.data = Uri.parse("mailto:") // only email apps should handle this
                            intent.putExtra(Intent.EXTRA_EMAIL, arrayOf(email))
                            context.startActivity(intent)
                        }
                    )
                }
            }
            card.addresses.forEach { address ->
                Column(modifier = Modifier.padding(vertical = 8.dp)) {
                    Text(stringResource(R.string.ContactDetails_Address), style = MaterialTheme.typography.caption)
                    if (address.street.isNotEmpty()) {
                        Text(address.street, style = MaterialTheme.typography.body1, fontWeight = FontWeight.SemiBold)
                    }
                    if (address.streetLine2.isNotEmpty()) {
                        Text(address.streetLine2, style = MaterialTheme.typography.body1, fontWeight = FontWeight.SemiBold)
                    }
                    Text("${address.postalCode} ${address.city}", style = MaterialTheme.typography.body1, fontWeight = FontWeight.SemiBold)
                    if (address.country.isNotEmpty()) {
                        Text(address.country, style = MaterialTheme.typography.body1, fontWeight = FontWeight.SemiBold)
                    }
                }
            }
        }
    }
}
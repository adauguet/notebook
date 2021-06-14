package com.adauguet.notebook.sync

import android.accounts.Account
import android.content.*
import android.os.Bundle
import android.util.Log
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.provider.ContactsContract
import android.provider.ContactsContract.CommonDataKinds.Phone
import android.provider.ContactsContract.CommonDataKinds.StructuredName
import android.provider.ContactsContract.CommonDataKinds.Email
import android.provider.ContactsContract.CommonDataKinds.Photo
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.MalformedURLException
import java.net.URL
import android.provider.ContactsContract.RawContacts
import android.content.ContentUris
import android.net.Uri
import com.adauguet.notebook.domain.ContactCard
import com.adauguet.notebook.domain.ContactEnum
import com.adauguet.notebook.domain.ContactUser
import com.adauguet.notebook.networking.WebService
import com.adauguet.notebook.networking.load
import com.adauguet.notebook.toTitleCase
import java.util.*

class SyncAdapter @JvmOverloads constructor(
    context: Context,
    autoInitialize: Boolean,
    allowParallelSyncs: Boolean = false
) : AbstractThreadedSyncAdapter(context, autoInitialize, allowParallelSyncs) {

    private val tag = "SyncAdapter"

    override fun onPerformSync(
        account: Account?,
        extras: Bundle?,
        authority: String?,
        provider: ContentProviderClient?,
        syncResult: SyncResult?
    ) {
        Log.i(tag, "onPerformSync")
        account?.let { account_ ->
            load(WebService(context).api.contacts(), failure = {
                Log.e(tag, "could not fetch contacts")
            }, success = { contacts ->
                Log.v(tag, "did fetch ${contacts.size} contacts")
                Thread {
                    Log.v(tag, "getting new contacts")
                    val ids = getLocalContactsIds(account_)

                    Log.v(tag, "deleting local contacts")
                    deleteContacts(ids)

                    Log.v(tag, "inserting new contacts")
                    insertContacts(contacts, account_)
                }.start()
            })
        }
    }

    private fun deleteContacts(ids: List<Long>) {
        val batchOperation = BatchOperation(context.contentResolver)
        val uri = RawContacts.CONTENT_URI.buildUpon().appendQueryParameter(ContactsContract.CALLER_IS_SYNCADAPTER, "true").build()
        for (id in ids) {
            batchOperation.add(ContentProviderOperation.newDelete(ContentUris.withAppendedId(uri, id)).build())
        }
        batchOperation.execute()
    }

    private fun insertContacts(contacts: List<ContactEnum>, account: Account) {
        for (contact in contacts) {
            when (contact) {
                is ContactUser ->
                    insertContactUser(contact, account)
                is ContactCard ->
                    insertContactCard(contact, account)
            }
        }
    }

    private fun insertContactCard(contact: ContactCard, account: Account): List<Uri?> {
        val batchOperation = BatchOperation(context.contentResolver)

        // Account
        batchOperation.add(ContentProviderOperation.newInsert(RawContacts.CONTENT_URI.buildUpon().appendQueryParameter(ContactsContract.CALLER_IS_SYNCADAPTER, "true").build())
            .withValue(RawContacts.ACCOUNT_TYPE, account.type)
            .withValue(RawContacts.ACCOUNT_NAME, account.name).build())

        // Last name
        batchOperation.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
            .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
            .withValue(ContactsContract.Data.MIMETYPE, StructuredName.CONTENT_ITEM_TYPE)
            .withValue(StructuredName.FAMILY_NAME, contact.familyName.uppercase(Locale.ROOT))
            .withValue(StructuredName.GIVEN_NAME, contact.givenName.toTitleCase()).build())

        // Phones
        for (phone in contact.phoneNumbers) {
            // Inserts the specified phone number and type as a Phone data row
            batchOperation.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                /*
                 * Sets the value of the raw contact id column to the new raw contact ID returned
                 * by the first operation in the batch.
                 */
                .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                // Sets the data row's MIME type to Phone
                .withValue(ContactsContract.Data.MIMETYPE, Phone.CONTENT_ITEM_TYPE)
                // Sets the phone number and type
                .withValue(Phone.NUMBER, phone)
                .withValue(Phone.TYPE, Phone.TYPE_MOBILE).build())
        }

        // Emails
        for (email in contact.emails) {
            batchOperation.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                .withValue(ContactsContract.Data.MIMETYPE, Email.CONTENT_ITEM_TYPE)
                .withValue(Email.ADDRESS, email)
                .withValue(Email.TYPE, Email.TYPE).build())
        }

        // Avatar
        contact.imageURL?.let { url ->
            val buffer = downloadAvatar(url)
            if (buffer != null) {
                batchOperation.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                    .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                    .withValue(ContactsContract.Data.MIMETYPE, Photo.CONTENT_ITEM_TYPE)
                    .withValue(Photo.PHOTO, buffer)
                    .withValue(Photo.MIMETYPE, Photo.CONTENT_ITEM_TYPE).build())
            } else {
                Log.w(tag, "avatar buffer should not be null")
            }
        }

        return batchOperation.execute()
    }

    private fun insertContactUser(contact: ContactUser, account: Account): List<Uri?> {
        val batchOperation = BatchOperation(context.contentResolver)

        // Account
        batchOperation.add(ContentProviderOperation.newInsert(RawContacts.CONTENT_URI.buildUpon().appendQueryParameter(ContactsContract.CALLER_IS_SYNCADAPTER, "true").build())
            .withValue(RawContacts.ACCOUNT_TYPE, account.type)
            .withValue(RawContacts.ACCOUNT_NAME, account.name).build())

        // Last name
        batchOperation.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
            .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
            .withValue(ContactsContract.Data.MIMETYPE, StructuredName.CONTENT_ITEM_TYPE)
            .withValue(StructuredName.FAMILY_NAME, contact.familyName.uppercase(Locale.ROOT))
            .withValue(StructuredName.GIVEN_NAME, contact.givenName.toTitleCase()).build())

        // Phones
        for (phone in contact.phoneNumbers) {
            // Inserts the specified phone number and type as a Phone data row
            batchOperation.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                /*
                 * Sets the value of the raw contact id column to the new raw contact ID returned
                 * by the first operation in the batch.
                 */
                .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                // Sets the data row's MIME type to Phone
                .withValue(ContactsContract.Data.MIMETYPE, Phone.CONTENT_ITEM_TYPE)
                // Sets the phone number and type
                .withValue(Phone.NUMBER, phone)
                .withValue(Phone.TYPE, Phone.TYPE_MOBILE).build())
        }

        // Emails
        for (email in contact.emails) {
            batchOperation.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                .withValue(ContactsContract.Data.MIMETYPE, Email.CONTENT_ITEM_TYPE)
                .withValue(Email.ADDRESS, email)
                .withValue(Email.TYPE, Email.TYPE).build())
        }

        // Avatar
        contact.avatarURL?.let { url ->
            val buffer = downloadAvatar(url)
            if (buffer != null) {
                batchOperation.add(ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                    .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                    .withValue(ContactsContract.Data.MIMETYPE, Photo.CONTENT_ITEM_TYPE)
                    .withValue(Photo.PHOTO, buffer)
                    .withValue(Photo.MIMETYPE, Photo.CONTENT_ITEM_TYPE).build())
            } else {
                Log.w(tag, "avatar buffer should not be null")
            }
        }

        return batchOperation.execute()
    }

    private fun getLocalContactsIds(account: Account): List<Long> {
        val resolver = context.contentResolver
        val cursor = resolver.query(
            RawContacts.CONTENT_URI.buildUpon().appendQueryParameter(ContactsContract.CALLER_IS_SYNCADAPTER, "true").build(),
            arrayOf(RawContacts._ID),
            "${RawContacts.ACCOUNT_TYPE} ='com.adauguet.notebook' AND ${RawContacts.ACCOUNT_NAME}=?",
            arrayOf(account.name),
            null
        )
        val ids = mutableListOf<Long>()
        cursor?.let { c ->
            while (c.moveToNext()) {
                ids.add(c.getLong(0))
            }
        }
        cursor?.close()
        return ids
    }

    private fun downloadAvatar(avatarUrl: URL): ByteArray? {
        try {
            Log.i(tag, "Downloading avatar: $avatarUrl")
            // Request the avatar image from the server, and create a bitmap
            // object from the stream we get back.
            val connection = avatarUrl.openConnection() as HttpURLConnection
            connection.connect()
            Log.i(tag, "Connection")
            return try {
                val options = BitmapFactory.Options()
                val avatar = BitmapFactory.decodeStream(
                    connection.inputStream,
                    null, options
                )
                Log.i(tag, "Received avatar")

                // Take the image we received from the server, whatever format it
                // happens to be in, and convert it to a JPEG image. Note: we're
                // not resizing the avatar - we assume that the image we get from
                // the server is a reasonable size...
                Log.i(tag, "Converting avatar to JPEG")
                val convertStream = ByteArrayOutputStream(
                    avatar!!.width * avatar.height * 4
                )
                avatar.compress(Bitmap.CompressFormat.JPEG, 95, convertStream)
                convertStream.flush()
                convertStream.close()
                // On pre-Honeycomb systems, it's important to call recycle on bitmaps
                avatar.recycle()
                convertStream.toByteArray()
            } finally {
                connection.disconnect()
            }
        } catch (e: MalformedURLException) {
            // A bad URL - nothing we can really do about it here...
            Log.e(tag, "Malformed avatar URL: $avatarUrl")
        } catch (e: IOException) {
            // If we're unable to download the avatar, it's a bummer but not the
            // end of the world. We'll try to get it next time we sync.
            Log.e(tag, "Failed to download user avatar $avatarUrl: ${e.localizedMessage}")
        }
        return null
    }
}
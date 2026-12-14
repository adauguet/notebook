package com.adauguet.notebook.sync

import android.content.*

import android.provider.ContactsContract

import android.net.Uri
import android.os.RemoteException
import android.util.Log


class BatchOperation(private val resolver: ContentResolver) {
    private val tag = "BatchOperation"

    // List for storing the batch mOperations
    private val operations: ArrayList<ContentProviderOperation> = ArrayList()
    var size = operations.size

    fun add(contentProviderOperation: ContentProviderOperation) {
        operations.add(contentProviderOperation)
    }

    fun execute(): List<Uri?> {
        Log.d(tag, "execute")
        var resultUris: List<Uri?> = ArrayList()
        if (operations.size == 0) {
            return resultUris
        }
        // Apply the mOperations to the content provider
        try {
            resultUris = resolver.applyBatch(ContactsContract.AUTHORITY, operations).mapNotNull { it.uri }
        } catch (e1: OperationApplicationException) {
            Log.e(tag, "storing contact data failed", e1)
        } catch (e2: RemoteException) {
            Log.e(tag, "storing contact data failed", e2)
        }
        operations.clear()
        return resultUris
    }
}

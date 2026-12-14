package com.adauguet.notebook.domain

class Auth (emailStr: String, passwordStr: String) {
    private val email = Email(emailStr)
    private val password = Password(emailStr, passwordStr)

    override fun toString(): String = "($email, $password)"
}
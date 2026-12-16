package com.gekocall.gekocall

/// Utilidades para comparar números de teléfono con y sin prefijo de país.
object NumberUtils {
    fun digits(number: String): String = number.filter { it.isDigit() }

    fun sameNumber(a: String, b: String): Boolean {
        val x = digits(a)
        val y = digits(b)
        if (x.isEmpty() || y.isEmpty()) return false
        if (x == y) return true
        val n = minOf(x.length, y.length)
        if (n < 7) return false
        return x.takeLast(n) == y.takeLast(n)
    }
}

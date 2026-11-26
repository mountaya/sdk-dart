package com.mountaya.flutter.elements

/**
 * The credit [text] states where it is a TileJSON: a JSON object naming its `tilejson` version and a non-empty
 * string `attribution`, which is answered; null where it is no JSON object, names no version, or states no
 * credit. Only the object's own members are read, a later member of one name standing over an earlier one as
 * JSON reads it; a value nested in a member is passed over whole, up to [MAX_DEPTH] levels deep, past which
 * the text is read as no TileJSON.
 *
 * It is read here rather than by `org.json`, whose classes the host JVM's unit tests see only as stubs.
 */
internal fun tileJsonAttribution(text: String): String? =
    try {
        JsonScan(text).tileJsonAttribution()
    } catch (malformed: IllegalArgumentException) {
        null
    }

/** How deep a value nested in a TileJSON's member may be before the text is read as no TileJSON. */
private const val MAX_DEPTH = 64

/** A reader of one JSON text, from its start, refusing what JSON does not write. */
private class JsonScan(
    private val text: String,
) {
    private var at = 0

    /** The credit the object [text] holds states, where it names a `tilejson` version. */
    fun tileJsonAttribution(): String? {
        space()
        expect('{')
        var isTileJson = false
        var attribution: String? = null
        space()
        if (peek() == '}') {
            at += 1
        } else {
            while (true) {
                space()
                val key = string()
                space()
                expect(':')
                space()
                when (key) {
                    "tilejson" -> {
                        isTileJson = true
                        value(1)
                    }
                    "attribution" ->
                        attribution =
                            if (peek() == '"') {
                                string()
                            } else {
                                value(1)
                                null
                            }
                    else -> value(1)
                }
                space()
                when (next()) {
                    ',' -> continue
                    '}' -> break
                    else -> throw IllegalArgumentException("a member is followed by neither `,` nor `}`")
                }
            }
        }
        space()
        require(at == text.length) { "text follows the object" }
        return if (isTileJson && !attribution.isNullOrEmpty()) attribution else null
    }

    /** Passes over one value, nested [depth] levels deep. */
    private fun value(depth: Int) {
        require(depth <= MAX_DEPTH) { "a value nested too deep" }
        when (peek()) {
            '"' -> string()
            '{' -> {
                at += 1
                space()
                if (peek() == '}') {
                    at += 1
                    return
                }
                while (true) {
                    space()
                    string()
                    space()
                    expect(':')
                    space()
                    value(depth + 1)
                    space()
                    when (next()) {
                        ',' -> continue
                        '}' -> return
                        else -> throw IllegalArgumentException("a member is followed by neither `,` nor `}`")
                    }
                }
            }
            '[' -> {
                at += 1
                space()
                if (peek() == ']') {
                    at += 1
                    return
                }
                while (true) {
                    space()
                    value(depth + 1)
                    space()
                    when (next()) {
                        ',' -> continue
                        ']' -> return
                        else -> throw IllegalArgumentException("an item is followed by neither `,` nor `]`")
                    }
                }
            }
            't' -> word("true")
            'f' -> word("false")
            'n' -> word("null")
            else -> number()
        }
    }

    /** Reads a string, its escapes read, from its opening quote to its closing one. */
    private fun string(): String {
        expect('"')
        val read = StringBuilder()
        while (true) {
            val char = next()
            when {
                char == '"' -> return read.toString()
                char == '\\' ->
                    when (val escaped = next()) {
                        '"', '\\', '/' -> read.append(escaped)
                        'b' -> read.append('\b')
                        'f' -> read.append('\u000C')
                        'n' -> read.append('\n')
                        'r' -> read.append('\r')
                        't' -> read.append('\t')
                        'u' -> {
                            require(at + 4 <= text.length) { "an escape short of four digits" }
                            val code = text.substring(at, at + 4).toIntOrNull(HEX)
                            require(code != null) { "an escape of no four hexadecimal digits" }
                            read.append(code.toChar())
                            at += 4
                        }
                        else -> throw IllegalArgumentException("an escape JSON does not write")
                    }
                char < ' ' -> throw IllegalArgumentException("a control character in a string")
                else -> read.append(char)
            }
        }
    }

    /** Passes over a number as JSON writes one. */
    private fun number() {
        val start = at
        if (peek() == '-') at += 1
        digits()
        if (peek() == '.') {
            at += 1
            digits()
        }
        if (peek() == 'e' || peek() == 'E') {
            at += 1
            if (peek() == '+' || peek() == '-') at += 1
            digits()
        }
        require(at > start) { "no value" }
    }

    /** Passes over one digit or more. */
    private fun digits() {
        val start = at
        while (peek()?.isAsciiDigit() == true) at += 1
        require(at > start) { "a number with no digit" }
    }

    /** Passes over [literal], written exactly. */
    private fun word(literal: String) {
        require(text.startsWith(literal, at)) { "no value" }
        at += literal.length
    }

    /** Passes over the white space JSON allows between its tokens. */
    private fun space() {
        while (peek() == ' ' || peek() == '\t' || peek() == '\n' || peek() == '\r') at += 1
    }

    private fun expect(char: Char) {
        require(next() == char) { "`$char` expected" }
    }

    private fun peek(): Char? = if (at < text.length) text[at] else null

    private fun next(): Char {
        require(at < text.length) { "the text ends early" }
        return text[at++]
    }

    private fun Char.isAsciiDigit(): Boolean = this in '0'..'9'

    private companion object {
        const val HEX = 16
    }
}

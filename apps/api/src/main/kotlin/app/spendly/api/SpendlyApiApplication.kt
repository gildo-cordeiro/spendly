package app.spendly.api

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication

@SpringBootApplication
class SpendlyApiApplication

fun main(args: Array<String>) {
    runApplication<SpendlyApiApplication>(*args)
}

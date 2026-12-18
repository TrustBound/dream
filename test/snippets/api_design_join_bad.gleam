//// API design rule 5, what not to do: a person who lives for one call is
//// joined with a service that lives for the whole app.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub fn approve(invoice: Invoice, billing: Billing, clerk: Person) {
  let billing_as_clerk = bind_person(billing, clerk)

  approve_invoice(invoice, billing_as_clerk)
}

pub type Invoice {
  Invoice(id: Int)
}

pub type Billing {
  Billing
}

pub type Person {
  Person(id: Int, organization: String)
}

pub type BillingAs {
  BillingAs(billing: Billing, person: Person)
}

pub fn bind_person(billing: Billing, person: Person) -> BillingAs {
  BillingAs(billing:, person:)
}

pub fn approve_invoice(
  invoice: Invoice,
  _billing: BillingAs,
) -> Result(Invoice, Nil) {
  Ok(invoice)
}

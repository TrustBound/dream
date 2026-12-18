//// API design rules 2 and 5: the person comes as the label `by:`, apart from
//// the service that does the work.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub fn approve(invoice: Invoice, billing: Billing, clerk: Person) {
  invoice |> approve_invoice(billing, by: clerk)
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

pub fn approve_invoice(
  invoice: Invoice,
  _billing: Billing,
  by _person: Person,
) -> Result(Invoice, Nil) {
  Ok(invoice)
}

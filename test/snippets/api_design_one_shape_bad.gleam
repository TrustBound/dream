//// API design rule 6, what not to do: related calls each take the person
//// under another label, and in another place.
//// The functions and types below the example stand in for a real package,
//// so the test needs no database and no network.

pub type Billing {
  Billing
}

pub type Person {
  Person(id: Int, organization: String)
}

pub type InvoiceRequest {
  InvoiceRequest(amount: Int)
}

pub fn handle(
  billing: Billing,
  invoice_id: Int,
  request: InvoiceRequest,
  clerk: Person,
) -> List(Nil) {
  [
    load_invoice(billing, invoice_id, as_person: clerk),
    approve_invoice(billing, invoice_id, by: clerk),
    create_invoice(request, started_by: clerk),
  ]
}

pub fn load_invoice(
  _billing: Billing,
  _id: Int,
  as_person _person: Person,
) -> Nil {
  Nil
}

pub fn approve_invoice(_billing: Billing, _id: Int, by _person: Person) -> Nil {
  Nil
}

pub fn create_invoice(
  _request: InvoiceRequest,
  started_by _person: Person,
) -> Nil {
  Nil
}

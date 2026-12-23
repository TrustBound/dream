//// API design rule 6: related calls share one shape. The subject comes
//// first, then the service, then the person as `by:`.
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
    load_invoice(invoice_id, billing, by: clerk),
    approve_invoice(invoice_id, billing, by: clerk),
    create_invoice(request, billing, by: clerk),
  ]
}

pub fn load_invoice(_id: Int, _billing: Billing, by _person: Person) -> Nil {
  Nil
}

pub fn approve_invoice(_id: Int, _billing: Billing, by _person: Person) -> Nil {
  Nil
}

pub fn create_invoice(
  _request: InvoiceRequest,
  _billing: Billing,
  by _person: Person,
) -> Nil {
  Nil
}

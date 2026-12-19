//// API design rule 11: a few outcomes are a type with one case for each.

pub type Access {
  /// The person may do this to none of them.
  NoAccess(reason: String)
  /// Only to the things the person owns.
  OwnAccess(owner: String)
  /// To everything in the organization.
  FullAccess
}

//// Naming conventions: Authentication and Authorization
////
//// `authenticate_{noun}` finds out who someone is, `authorize_{noun}`
//// finds out what they can do, and `check_{noun}_permission` tests one
//// permission.

import dream/http/api.{type Request, get_header}
import gleam/list.{contains}
import gleam/option.{Some}
import gleam/result.{try}

pub type Role {
  Reader
  Editor
}

pub type User {
  User(id: Int, name: String, role: Role)
}

pub type Credentials {
  Credentials(username: String, password: String)
}

pub type Article {
  Article(id: Int, author_id: Int)
}

pub type Permission {
  ReadArticles
  EditArticles
}

pub type AuthError {
  InvalidCredentials
  InvalidToken
  Forbidden
}

const ada = User(id: 1, name: "Ada", role: Editor)

pub fn authenticate_user(credentials: Credentials) -> Result(User, AuthError) {
  case credentials {
    Credentials(username: "ada", password: "correct-horse") -> Ok(ada)
    _ -> Error(InvalidCredentials)
  }
}

pub fn authenticate_token(token: String) -> Result(User, AuthError) {
  case token {
    "token-ada" -> Ok(ada)
    _ -> Error(InvalidToken)
  }
}

pub fn authenticate_request(request: Request) -> Result(User, AuthError) {
  case get_header(request.headers, "Authorization") {
    Some("Bearer " <> token) -> authenticate_token(token)
    _ -> Error(InvalidToken)
  }
}

pub fn authorize_user(user: User, article: Article) -> Result(Nil, AuthError) {
  case can_edit(user, article) {
    True -> Ok(Nil)
    False -> Error(Forbidden)
  }
}

pub fn authorize_request(
  request: Request,
  article: Article,
) -> Result(Nil, AuthError) {
  use user <- try(authenticate_request(request))
  authorize_user(user, article)
}

pub fn check_user_permission(user: User, permission: Permission) -> Bool {
  contains(role_permissions(user.role), permission)
}

pub fn check_request_permission(
  request: Request,
  permission: Permission,
) -> Bool {
  case authenticate_request(request) {
    Ok(user) -> check_user_permission(user, permission)
    Error(InvalidToken) | Error(Forbidden) | Error(InvalidCredentials) -> False
  }
}

fn role_permissions(role: Role) -> List(Permission) {
  case role {
    Reader -> [ReadArticles]
    Editor -> [ReadArticles, EditArticles]
  }
}

fn can_edit(user: User, article: Article) -> Bool {
  user.id == article.author_id || user.role == Editor
}

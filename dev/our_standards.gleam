import dream_quality/command.{run_command_line}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_agent_document,
  set_baseline, set_document,
}
import dream_standards

pub fn main() -> Nil {
  run_command_line(create_dream_standards())
}

/// The standards of the package, for `main`.
pub fn create_dream_standards() -> Standards {
  create_standards()
  |> add_package(dream_standards.create_dream_standards())
  |> set_document("STANDARDS.md")
  |> set_baseline("standards_baseline")
  |> set_agent_document("AGENTS.md")
}

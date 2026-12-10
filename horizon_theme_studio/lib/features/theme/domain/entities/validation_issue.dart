enum IssueSeverity { error, warning }

/// Which editor section an issue belongs to, so the UI can jump there.
enum IssueSection { details, icons, style, fonts, wallpapers }

class ValidationIssue {
  const ValidationIssue(this.severity, this.section, this.message);

  final IssueSeverity severity;
  final IssueSection section;
  final String message;

  bool get isError => severity == IssueSeverity.error;
}

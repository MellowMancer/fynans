/// How the recipients list is ordered.
enum RecipientSort {
  recent('Recent'),
  name('Name'),
  spent('Most spent'),
  received('Most received'),
  count('Most transactions');

  const RecipientSort(this.label);

  final String label;
}

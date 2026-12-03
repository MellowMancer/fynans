/// How the people list is ordered.
enum PersonSort {
  recent('Recent'),
  name('Name'),
  spent('Most spent'),
  received('Most received'),
  count('Most transactions');

  const PersonSort(this.label);

  final String label;
}

enum ArtworkType {
  all('All types', null),
  painting('Paintings', 'Painting'),
  drawing('Drawings', 'Drawing'),
  print('Prints', 'Print'),
  photograph('Photographs', 'Photograph'),
  sculpture('Sculptures', 'Sculpture');

  const ArtworkType(this.label, this.apiValue);

  final String label;
  final String? apiValue;
}

class CommandResponseDto {
  const CommandResponseDto({
    required this.message,
  });

  final String message;

  factory CommandResponseDto.fromJson(Map<String, dynamic> json) {
    return CommandResponseDto(
      message: json['message']?.toString() ?? 'Perintah berhasil dikirim.',
    );
  }
}

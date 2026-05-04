class AccountGroupDto {
  final int id;
  final String code;
  final String name;
  final List<AccountMemberDto> members;

  AccountGroupDto({
    required this.id,
    required this.code,
    required this.name,
    required this.members,
  });

  factory AccountGroupDto.fromJson(Map<String, dynamic> json) {
    return AccountGroupDto(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      members: (json['members'] as List<dynamic>? ?? [])
          .map((e) => AccountMemberDto.fromJson(e))
          .toList(),
    );
  }
}

class AccountMemberDto {
  final int accountId;
  final String username;

  AccountMemberDto({required this.accountId, required this.username});

  factory AccountMemberDto.fromJson(Map<String, dynamic> json) {
    return AccountMemberDto(
      accountId: json['accountId'],
      username: json['username'],
    );
  }
}

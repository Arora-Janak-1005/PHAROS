import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharos/account_store.dart';
import 'package:pharos/native/pharos_native.dart';

void main() {
  test('accounts: one per SIM number, name kept, wrong password refused, a new password keeps the name', () async {
    AccountStore.dirOverride = await Directory.systemTemp.createTemp('pharos_acct');
    expect(await AccountStore.exists('9000000001'), false);
    expect(await AccountStore.login('9000000001', 'Passw0rdX'), null); // nothing to verify against yet
    expect(await AccountStore.create('9000000001', 'Asha Rao', 'Passw0rdX'), true);
    expect(await AccountStore.create('9000000001', 'Someone Else', 'Passw0rdY'), false); // one account per number
    expect(await AccountStore.create('9000000002', 'Ravi Kumar', 'Passw0rdZ'), true); // the second SIM has its own
    expect(await AccountStore.login('9000000001', 'Passw0rdX'), 'Asha Rao');
    expect(await AccountStore.login('9000000002', 'Passw0rdZ'), 'Ravi Kumar');
    expect(await AccountStore.login('9000000001', 'passw0rdx'), null); // wrong password
    expect(await AccountStore.login('9000000001', 'Passw0rdZ'), null); // the other SIM's password
    final stored = await File('${AccountStore.dirOverride!.path}/accounts.json').readAsString();
    expect(stored.contains('Passw0rd'), false); // the password itself is never written
    expect(await AccountStore.setPassword('9000000009', 'Whatever12'), false); // no account for that number
    expect(await AccountStore.setPassword('9000000001', 'Brandn3wPw'), true);
    expect(await AccountStore.login('9000000001', 'Passw0rdX'), null);
    expect(await AccountStore.login('9000000001', 'Brandn3wPw'), 'Asha Rao');
    expect(await AccountStore.login('9000000002', 'Passw0rdZ'), 'Ravi Kumar'); // the other account is untouched
    expect(await AccountStore.nameOf('9000000002'), 'Ravi Kumar');
  });

  test('a SIM number is the same key however the carrier writes it', () {
    expect(const SimInfo(1, 'airtel', '+919000000001').key, '9000000001');
    expect(const SimInfo(1, 'airtel', '09000000001').key, '9000000001');
    expect(const SimInfo(1, 'airtel', '9000000001').key, '9000000001');
    expect(const SimInfo(2, 'jio', '').key, ''); // a SIM that does not publish its number
  });
}

// Note: Written to be run with the Clarinet test runner.
// Covers register, duplicate register error, partial update.

import { Clarinet, Chain, Account, Tx, types } from "clarinet";

Clarinet.test({
  name: "register: yeni kullanici profil olusturur",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const alice = accounts.get("wallet_1")!;
    const block = chain.mineBlock([
      Tx.contractCall("profile-registry", "register", [
        types.some(types.utf8("Alice")),
        types.some(types.utf8("Merhaba ben Alice")),
        types.some(types.utf8("https://example.com/a.png")),
      ], alice.address),
    ]);

    block.receipts[0].result.expectOk().expectBool(true);

    const res = chain.callReadOnlyFn("profile-registry", "get-profile", [types.principal(alice.address)], alice.address);
    res.expectSome().expectTuple();
  }
});

Clarinet.test({
  name: "register: iki kez kayita izin verilmez",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const alice = accounts.get("wallet_1")!;
    const block = chain.mineBlock([
      Tx.contractCall("profile-registry", "register", [types.none(), types.none(), types.none()], alice.address),
      Tx.contractCall("profile-registry", "register", [types.none(), types.none(), types.none()], alice.address),
    ]);

    block.receipts[0].result.expectOk();
    block.receipts[1].result.expectErr().expectUint(101);
  }
});

Clarinet.test({
  name: "update: parcali guncelleme calisir",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const alice = accounts.get("wallet_1")!;
    const blk = chain.mineBlock([
      Tx.contractCall("profile-registry", "register", [types.none(), types.none(), types.none()], alice.address),
      Tx.contractCall("profile-registry", "update", [types.some(types.utf8("Yeni Ad")), types.none(), types.none()], alice.address),
    ]);
    blk.receipts[0].result.expectOk();
    blk.receipts[1].result.expectOk();

    const res = chain.callReadOnlyFn("profile-registry", "get-profile", [types.principal(alice.address)], alice.address);
    const profile = res.expectSome().expectTuple();
    profile;
  }
});

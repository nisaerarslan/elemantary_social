// Tests end-to-end flow: profile -> follow -> message -> reputation.
import { Clarinet, Chain, Account, Tx, types } from "clarinet";

Clarinet.test({
  name: "profil + takip + mesaj + itibar entegrasyon senaryosu",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const alice = accounts.get("wallet_1")!;
    const bob = accounts.get("wallet_2")!;

    const b1 = chain.mineBlock([
      Tx.contractCall("profile-registry", "register", [types.some(types.utf8("Alice")), types.none(), types.none()], alice.address),
      Tx.contractCall("profile-registry", "register", [types.some(types.utf8("Bob")), types.none(), types.none()], bob.address),
    ]);
    b1.receipts[0].result.expectOk();
    b1.receipts[1].result.expectOk();

    const b2 = chain.mineBlock([
      Tx.contractCall("follow-system", "follow", [types.principal(bob.address)], alice.address),
      Tx.contractCall("messaging", "send", [types.principal(bob.address), types.utf8("Merhaba Bob")], alice.address),
      Tx.contractCall("reputation-system", "add-positive", [types.principal(bob.address)], alice.address),
    ]);

    b2.receipts[0].result.expectOk();
    b2.receipts[1].result.expectOk();
    b2.receipts[2].result.expectOk();
  }
});

// pozitif ve negatif itibar, self ve rate-limit kontrolleri
import { Clarinet, Chain, Account, Tx, types } from "clarinet";

Clarinet.test({
  name: "pozitif ve negatif itibar, self ve rate-limit kontrolleri",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const alice = accounts.get("wallet_1")!;
    const bob = accounts.get("wallet_2")!;

    // self rate engeli
    const s1 = chain.mineBlock([
      Tx.contractCall("reputation-system", "add-positive", [types.principal(alice.address)], alice.address),
    ]);
    s1.receipts[0].result.expectErr().expectUint(400);

    // normal oy ve hiz siniri
    const b1 = chain.mineBlock([
      Tx.contractCall("reputation-system", "add-positive", [types.principal(bob.address)], alice.address),
    ]);
    b1.receipts[0].result.expectOk();

    const b2 = chain.mineBlock([
      Tx.contractCall("reputation-system", "add-negative", [types.principal(bob.address)], alice.address),
    ]);
    b2.receipts[0].result.expectErr().expectUint(401);
  }
});

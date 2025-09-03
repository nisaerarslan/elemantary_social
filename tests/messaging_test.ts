// mesaj gonderme ve okuma, admin block ve admin delete
import { Clarinet, Chain, Account, Tx, types } from "clarinet";

Clarinet.test({
  name: "mesaj gonderme ve okuma",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const alice = accounts.get("wallet_1")!;
    const bob = accounts.get("wallet_2")!;

    const b = chain.mineBlock([
      Tx.contractCall("messaging", "send", [types.principal(bob.address), types.utf8("selam")], alice.address),
    ]);
    const id = b.receipts[0].result.expectOk().expectUint(1);

    const m = chain.callReadOnlyFn("messaging", "get-message", [types.uint(1)], alice.address);
    m.expectSome().expectTuple();
  }
});

Clarinet.test({
  name: "admin block ve admin delete",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get("deployer")!;
    const alice = accounts.get("wallet_1")!;

    const b1 = chain.mineBlock([
      Tx.contractCall("messaging", "block-sender", [types.principal(alice.address), types.bool(true)], deployer.address),
    ]);
    b1.receipts[0].result.expectOk();

    const b2 = chain.mineBlock([
      Tx.contractCall("messaging", "send", [types.principal(deployer.address), types.utf8("deneme")], alice.address),
    ]);
    b2.receipts[0].result.expectErr().expectUint(302);

    const b3 = chain.mineBlock([
      Tx.contractCall("messaging", "send", [types.principal(alice.address), types.utf8("kendi")], deployer.address),
    ]);
    b3.receipts[0].result.expectErr().expectUint(301);
  }
});

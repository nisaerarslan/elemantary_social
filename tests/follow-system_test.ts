// follow/unfollow akışı, self-follow hatası.
import { Clarinet, Chain, Account, Tx, types } from "clarinet";

Clarinet.test({
  name: "follow/unfollow temel akisi",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const alice = accounts.get("wallet_1")!;
    const bob = accounts.get("wallet_2")!;

    const b1 = chain.mineBlock([
      Tx.contractCall("follow-system", "follow", [types.principal(bob.address)], alice.address),
    ]);
    b1.receipts[0].result.expectOk();

    const isFollowing = chain.callReadOnlyFn("follow-system", "is-following", [types.principal(alice.address), types.principal(bob.address)], alice.address);
    isFollowing.expectBool(true);

    const b2 = chain.mineBlock([
      Tx.contractCall("follow-system", "unfollow", [types.principal(bob.address)], alice.address),
    ]);
    b2.receipts[0].result.expectOk();

    const isFollowing2 = chain.callReadOnlyFn("follow-system", "is-following", [types.principal(alice.address), types.principal(bob.address)], alice.address);
    isFollowing2.expectBool(false);
  }
});

Clarinet.test({
  name: "kendi kendini takip edemez",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const alice = accounts.get("wallet_1")!;
    const blk = chain.mineBlock([
      Tx.contractCall("follow-system", "follow", [types.principal(alice.address)], alice.address),
    ]);
    blk.receipts[0].result.expectErr().expectUint(200);
  }
});

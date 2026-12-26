import { applyBuild } from '@features/settings/model/apply_build';
import { applyIndividualDefaults } from '@features/settings/model/apply_defaults';
import { SimOptions, StatWeightsRequest } from '@generated/proto/api';
import { APLRotation } from '@generated/proto/apl';
import { UnitReference_Type as UnitType } from '@generated/proto/common';
import { UnitReference } from '@generated/proto/common';
import { PlayerSpecs } from '@sim/player/specs';
import { withAverageHitInDps } from '@sim/proto/equipped_item';
import { extendPlayerProtoWithMissingEffects } from '@sim/proto/proto_migration';
import { StatSweepSettings } from '@sim/settings/stat_sweep_settings';
import { StatWeightActionSettings } from '@sim/settings/stat_weight_settings';
import { makeIndividualSim, serveRealDatabase } from '@testing/sim/individual_sim';
import { mkdirSync, writeFileSync } from 'node:fs';
import { beforeAll, expect, it, vi } from 'vitest';

vi.mock('@sim/workers/worker_pool', async () => (await import('@testing/sim/worker_pool')).idleWorkerPool());
beforeAll(serveRealDatabase);
const configs = import.meta.glob('../*/*/spec.ts*');
const presets = import.meta.glob('../*/*/presets.ts');
mkdirSync('/tmp/ep/req', { recursive: true });
const only = process.env.ONLY;
for (const [file, load] of Object.entries(configs)) {
	const path = file.replace('../', '').replace(/\/spec\.tsx?$/, '');
	if (only && !path.includes(only)) continue;
	it(path, async () => {
		const config = ((await load()) as any).default;
		const P = (await presets[file.replace(/spec\.tsx?$/, 'presets.ts')]!()) as any;
		const out: any[] = [];
		const all = Object.values(P);
		const gearSets = Object.entries(P).filter(([, v]: any) => v?.gear?.items && !v.epWeights && !v.talents);
		const eps = Object.entries(P).filter(([, v]: any) => v?.epWeights && !v.gear);
		const builds = [null, ...(config.presets.builds ?? [])];
		for (const build of builds) {
			const { sim, player, host } = await makeIndividualSim({ spec: config.spec, config });
			const h = Object.assign(host, { statWeightActionSettings: new StatWeightActionSettings(player, 'w', config.epStats), statSweepSettings: new StatSweepSettings(player, 's') });
			applyIndividualDefaults(h as any);
			if (build) applyBuild(build, host);
			const variants: any[] = [['own', null], ...gearSets.map(([k, v]: any) => [k, v.gear])];
			for (const [gname, g] of variants) {
				if (g) player.setGear(sim.db.lookupEquipmentSpec(g));
				const pp = player.toProto(false, true);
				extendPlayerProtoWithMissingEffects(pp, sim.db);
				const tanks = sim.raid.getTanks().length ? [UnitReference.create({ type: UnitType.Player, index: 0 })] : [];
				const req = StatWeightsRequest.create({ player: pp, raid: sim.raid.toProto(false, true), raidBuffs: sim.raid.getBuffs(), partyBuffs: player.getParty()!.getBuffs(), debuffs: sim.raid.getDebuffs(), encounter: sim.encounter.toProto(), simOptions: SimOptions.create({ iterations: 1000, randomSeed: 101n }), tanks, statsToWeigh: config.epStats, pseudoStatsToWeigh: config.epPseudoStats ?? [], epReferenceStat: config.dpsRefStat ?? config.epReferenceStat, hpsReferenceStat: config.epReferenceStat });
				const id = `${path.replace('/', '_')}__${(build ? `${build.group ?? ''}-${build.name}` : 'DEFAULT').replace(/[^A-Za-z0-9]+/g, '_')}__${gname}`;
				writeFileSync(`/tmp/ep/req/${id}.json`, StatWeightsRequest.toJsonString(req));
				const arr = player.getGear().asArray() as any[];
				const speed = (s: number) => player.getEquippedItem(s as any)?.item.weaponSpeed ?? 0;
				const w = build?.epWeights?.epWeights;
				out.push({ id, build: build?.name, group: build?.group, gear: gname, talents: player.getTalentsString(), items: arr.map(x => x?.item?.name ?? null), speed: [14, 15, 16].map(speed),
					ep: w ? { name: build.epWeights.name, raw: w.toProto(), merged: withAverageHitInDps(w, s => speed(s)).toProto() } : null,
					simple: build?.rotation?.rotation?.rotation ? APLRotation.toJson(build.rotation.rotation.rotation) : null });
			}
		}
		writeFileSync(`/tmp/ep/meta_${path.replace('/', '_')}.json`, JSON.stringify({ path, friendly: PlayerSpecs.fromProto(config.spec).friendlyName, eps: eps.map(([k, v]: any) => ({ k, name: v.name, raw: v.epWeights.toProto() })), epStats: config.epStats, epPseudo: config.epPseudoStats, ref: config.epReferenceStat, ratios: config.epRatios, listed: config.presets.epWeights.map((e: any) => e.name), defaultEp: config.defaults.epWeights?.toProto?.(), out }, null, 1));
		expect(all.length).toBeGreaterThan(0);
	});
}

// fxcalc measures what an item's effects are worth: it sims a build with the item, its plain stats taken off, against
// the same build without it. usage: fxcalc iterations jobs.json out.json
package main

import (
	"encoding/json"
	"fmt"
	"math"
	"os"
	"strconv"
	"sync"

	"github.com/wowsims/forever/sim"
	"github.com/wowsims/forever/sim/core"
	"github.com/wowsims/forever/sim/core/proto"
	"google.golang.org/protobuf/encoding/protojson"
	googleProto "google.golang.org/protobuf/proto"
)

type run struct {
	Name  string
	Slots map[string]int32   // slot -> item, 0 for none
	Stats map[string]float64 // added to the bonus stats
	Bare  bool               // without the enchant of the slot, as the empty slot it is compared with has none
}
type job struct {
	Key, Req string
	Runs     []run
}
type res struct {
	Dps, Se float64
	Err     string
}

func main() {
	sim.RegisterAll()
	n, _ := strconv.Atoi(os.Args[1])
	raw, _ := os.ReadFile(os.Args[2])
	var jobs []job
	if err := json.Unmarshal(raw, &jobs); err != nil {
		panic(err)
	}
	out := map[string]map[string]res{}
	var mu sync.Mutex
	type task struct {
		key  string
		base *proto.StatWeightsRequest
		r    run
	}
	ch := make(chan task)
	var wg sync.WaitGroup
	for w := 0; w < 4; w++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for t := range ch {
				raid := googleProto.Clone(t.base.Raid).(*proto.Raid)
				p := raid.Parties[0].Players[0]
				for s, id := range t.r.Slots {
					i, _ := strconv.Atoi(s)
					for len(p.Equipment.Items) <= i {
						p.Equipment.Items = append(p.Equipment.Items, &proto.ItemSpec{})
					}
					old := p.Equipment.Items[i]
					spec := &proto.ItemSpec{Id: id}
					if id != 0 && old != nil && !t.r.Bare {
						spec.Enchant = old.Enchant
					}
					p.Equipment.Items[i] = spec
				}
				b := &proto.UnitStats{Stats: make([]float64, 40), PseudoStats: make([]float64, 60)}
				if p.BonusStats != nil {
					copy(b.Stats, p.BonusStats.Stats)
					copy(b.PseudoStats, p.BonusStats.PseudoStats)
				}
				for k, v := range t.r.Stats {
					i, _ := strconv.Atoi(k)
					b.Stats[i] += v
				}
				p.BonusStats = b
				x := res{}
				func() {
					defer func() {
						if e := recover(); e != nil {
							x.Err = fmt.Sprint(e)[:min(200, len(fmt.Sprint(e)))]
						}
					}()
					r := core.RunRaidSim(&proto.RaidSimRequest{Raid: raid, Encounter: t.base.Encounter, SimOptions: &proto.SimOptions{Iterations: int32(n), RandomSeed: 101}})
					if r.Error != nil {
						x.Err = r.Error.Message[:min(200, len(r.Error.Message))]
						return
					}
					d := r.RaidMetrics.Parties[0].Players[0].Dps
					x.Dps, x.Se = d.Avg, d.Stdev/math.Sqrt(float64(n))
				}()
				mu.Lock()
				if out[t.key] == nil {
					out[t.key] = map[string]res{}
				}
				out[t.key][t.r.Name] = x
				mu.Unlock()
			}
		}()
	}
	for _, j := range jobs {
		raw, err := os.ReadFile(j.Req)
		if err != nil {
			panic(err)
		}
		req := &proto.StatWeightsRequest{}
		if err := (protojson.UnmarshalOptions{DiscardUnknown: true}).Unmarshal(raw, req); err != nil {
			panic(err)
		}
		for _, r := range j.Runs {
			ch <- task{j.Key, req, r}
		}
		fmt.Println(j.Key, len(j.Runs))
	}
	close(ch)
	wg.Wait()
	b, _ := json.Marshal(out)
	os.WriteFile(os.Args[3], b, 0644)
}

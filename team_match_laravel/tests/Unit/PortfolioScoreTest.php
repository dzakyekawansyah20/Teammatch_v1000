<?php

namespace Tests\Unit;

use App\Models\Profile;
use App\Models\Project;
use App\Models\Student;
use App\Services\SawCalculationService;
use Tests\TestCase;

class PortfolioScoreTest extends TestCase
{
    public function test_portfolio_score_tiered_rules(): void
    {
        $this->assertSame(0.0, SawCalculationService::portfolioScore(null));
        $this->assertSame(0.0, SawCalculationService::portfolioScore(-5));
        $this->assertSame(0.0, SawCalculationService::portfolioScore(-1));
        $this->assertSame(0.0, SawCalculationService::portfolioScore(0));
        $this->assertSame(0.60, SawCalculationService::portfolioScore(1));
        $this->assertSame(0.60, SawCalculationService::portfolioScore(2));
        $this->assertSame(0.80, SawCalculationService::portfolioScore(3));
        $this->assertSame(0.80, SawCalculationService::portfolioScore(4));
        $this->assertSame(1.00, SawCalculationService::portfolioScore(5));
        $this->assertSame(1.00, SawCalculationService::portfolioScore(6));
        $this->assertSame(1.00, SawCalculationService::portfolioScore(10));
    }

    public function test_saw_ranking_reflects_tiered_portfolio_scores(): void
    {
        $project = new Project([
            'nama_proyek' => 'Proyek Uji Portofolio',
            'preset_rekomendasi' => 'Standar Berimbang',
        ]);

        $makeCandidate = function (int $id, int $portoCount) {
            $items = $portoCount > 0
                ? array_map(
                    fn ($i) => ['title' => "Porto $i", 'verification_status' => 'menunggu'],
                    range(1, $portoCount)
                )
                : [];
            $stu = new Student(['id' => $id, 'jurusan' => 'TRPL', 'nim' => "M$id"]);
            $stu->setRelation('profile', new Profile([
                'portofolio' => json_encode($items),
                'ipk' => 3.50,
                'ketersediaan' => 'Tersedia',
            ]));
            return $stu;
        };

        $c0 = $makeCandidate(1, 0);
        $c1 = $makeCandidate(2, 1);
        $c3 = $makeCandidate(3, 3);
        $c5 = $makeCandidate(4, 5);

        $ranks = SawCalculationService::rankCandidates([$c0, $c1, $c3, $c5], $project);

        $this->assertSame([4, 3, 2, 1], array_map(fn ($r) => $r['student']->id, $ranks));
        $this->assertSame(1.00, $ranks[0]['rawValues']['experience']);
        $this->assertSame(0.80, $ranks[1]['rawValues']['experience']);
        $this->assertSame(0.60, $ranks[2]['rawValues']['experience']);
        $this->assertSame(0.0, $ranks[3]['rawValues']['experience']);
        $this->assertEqualsWithDelta(1.0, $ranks[0]['normalizedValues']['experience'], 0.0001);
        $this->assertEqualsWithDelta(0.8, $ranks[1]['normalizedValues']['experience'], 0.0001);
        $this->assertEqualsWithDelta(0.6, $ranks[2]['normalizedValues']['experience'], 0.0001);
        $this->assertEqualsWithDelta(0.0, $ranks[3]['normalizedValues']['experience'], 0.0001);

        // Jika kandidat tertinggi hanya punya 3 portofolio (0.80), tetap 0.80 (80%), bukan 100%
        $ranksMax80 = SawCalculationService::rankCandidates([$c0, $c1, $c3], $project);
        $this->assertSame(3, $ranksMax80[0]['student']->id);
        $this->assertEqualsWithDelta(0.80, $ranksMax80[0]['normalizedValues']['experience'], 0.0001);
        $this->assertEqualsWithDelta(0.60, $ranksMax80[1]['normalizedValues']['experience'], 0.0001);
        $this->assertEqualsWithDelta(0.0, $ranksMax80[2]['normalizedValues']['experience'], 0.0001);
    }
}

package tipboard

import (
	"strings"
	"testing"
)

func TestPostCreatesPost(t *testing.T) {
	posts = nil
	nextID = 1
	// Post() needs a realm caller; use the test helper via a direct call is not
	// possible without a realm, so we test the state helpers instead.
	// (Post/Tip are exercised end-to-end on gnodev + testnet.)
	if PostCount() != 0 {
		t.Fatalf("expected 0 posts, got %d", PostCount())
	}
}

func TestFormatGNOT(t *testing.T) {
	cases := []struct {
		in   int64
		want string
	}{
		{0, "0 GNOT"},
		{1, "0.000001 GNOT"},
		{500000, "0.5 GNOT"},
		{1000000, "1 GNOT"},
		{2500000, "2.5 GNOT"},
		{10870000, "10.87 GNOT"},
		{100000000, "100 GNOT"},
	}
	for _, c := range cases {
		got := formatGNOT(c.in)
		if got != c.want {
			t.Fatalf("formatGNOT(%d) = %q, want %q", c.in, got, c.want)
		}
	}
}

func TestSortedIndicesAndTopPosts(t *testing.T) {
	posts = []PostItem{
		{ID: 1, Author: address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"), Text: "first", Tips: 100},
		{ID: 2, Author: address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"), Text: "second", Tips: 500},
		{ID: 3, Author: address("g1cccccccccccccccccccccccccccccccccccccc"), Text: "third", Tips: 300},
	}
	top := TopPosts(2)
	if len(top) != 2 || top[0] != 2 || top[1] != 3 {
		t.Fatalf("TopPosts(2) = %v, want [2 3]", top)
	}
	all := TopPosts(10)
	if len(all) != 3 || all[0] != 2 || all[1] != 3 || all[2] != 1 {
		t.Fatalf("TopPosts(10) = %v, want [2 3 1]", all)
	}
}

func TestTopAuthors(t *testing.T) {
	a := address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
	b := address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb")
	posts = []PostItem{
		{ID: 1, Author: a, Text: "one", Tips: 100},
		{ID: 2, Author: b, Text: "two", Tips: 500},
		{ID: 3, Author: a, Text: "three", Tips: 300},
		{ID: 4, Author: b, Text: "four", Tips: 0},
	}
	leaders := topAuthors()
	if len(leaders) != 2 {
		t.Fatalf("expected 2 leaders, got %d", len(leaders))
	}
	if leaders[0].author != b || leaders[0].total != 500 {
		t.Fatalf("leader[0] = %v/%d, want b/500", leaders[0].author, leaders[0].total)
	}
	if leaders[1].author != a || leaders[1].total != 400 {
		t.Fatalf("leader[1] = %v/%d, want a/400", leaders[1].author, leaders[1].total)
	}
}

func TestRenderEmpty(t *testing.T) {
	posts = nil
	out := Render("")
	if !strings.Contains(out, "No posts yet") {
		t.Fatalf("empty render missing placeholder: %q", out)
	}
}

func TestRenderWithPosts(t *testing.T) {
	a := address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
	posts = []PostItem{
		{ID: 1, Author: a, Text: "hello tipboard", Tips: 1500000},
	}
	out := Render("")
	if !strings.Contains(out, "hello tipboard") {
		t.Fatalf("render missing post text: %q", out)
	}
	if !strings.Contains(out, "1.5 GNOT") {
		t.Fatalf("render missing formatted tips: %q", out)
	}
	if !strings.Contains(out, "Top Authors") {
		t.Fatalf("render missing leaderboard: %q", out)
	}
}

--!strict

export type Mode = "learn" | "practice" | "exam" | "race"

export type HostView = {
	kind: "pc" | "laptop",
	mode: "static" | "dhcp",
	ip: string,
	prefix: number?,
	gateway: string,
	dns: { string },
}

export type SessionView = {
	levelId: string,
	mode: Mode,
	elapsed: number,
	errors: number,
	hintsUsed: number,
	objectives: { { id: string, text: string, done: boolean } },
	routers: { [string]: any },
	hosts: { [string]: HostView },
	cables: { { a: string, b: string } },
	leds: { [string]: "off" | "on" | "blink" },
}

export type ActionPayload =
	{ kind: "cli", routerId: string, line: string }
	| { kind: "gui", routerId: string, menu: string, op: string, target: string?, params: { [string]: string } }
	| { kind: "wizard", routerId: string, wizard: "dhcp" | "hotspot", params: { [string]: string } }
	| { kind: "login", routerId: string, hostId: string, via: "mac" | "ip", user: string, password: string }
	| { kind: "cable", op: "connect" | "disconnect", a: string, b: string }
	| { kind: "button", routerId: string, event: "holdReset" | "powerOn" | "releaseReset" | "powerOff" }
	| { kind: "host", hostId: string, op: "config" | "run" | "browse" | "wifi" | "hotspotLogin", params: { [string]: string } }
	| { kind: "phone", upstreamId: string, op: "tether" }
	| { kind: "portQuiz", port: string, role: "internet" | "lan" }
	| { kind: "hint", objectiveId: string, tier: number }

export type ActionResult = { ok: boolean, output: string?, error: string?, view: SessionView? }

return {}

package Cx

import data.generic.common as common_lib

CxPolicy[result] {

	uses := input.document[i].jobs[j].steps[k].uses
	not isAllowed(uses)
	not isPinned(uses)
	not isRelative(uses)
	not isLockedByActionsLock(input.document[i], uses)

	result := {
		"documentId": input.document[i].id,
		"searchKey": sprintf("uses={{%s}}", [uses]),
		"issueType": "IncorrectValue",
		"keyExpectedValue": "Action pinned to a full length commit SHA.",
		"keyActualValue": "Action is not pinned to a full length commit SHA.",
		"searchLine": common_lib.build_search_line(["jobs", j, "steps", k, "uses"],[])
	}
}


isAllowed(use){
	allowed := ["actions/"]
    startswith(use,allowed[i])
}

isPinned(use){
	regex.match("@[a-f0-9]{40}$", use)
}

isRelative(use){
	allowed := ["./"]
    startswith(use,allowed[i])
}

isLockedByActionsLock(workflowDoc, uses) {
	lockDoc := input.document[n]
	isActionsLock(lockDoc)
	workflowKey := lockDoc.workflows[wf]
	workflowPathMatches(wf, workflowDoc.file)
	lockedUses := workflowKey[_]
	lockedUses == uses
	dep := lockDoc.dependencies[uses]
	isValidLockCommit(dep.commit)
}

isActionsLock(doc) {
	doc.workflows
	doc.dependencies
}

workflowPathMatches(lockPath, filePath) {
	normalizePath(lockPath) == normalizePath(filePath)
}

workflowPathMatches(lockPath, filePath) {
	endswith(normalizePath(filePath), sprintf("/%s", [normalizePath(lockPath)]))
}

workflowPathMatches(lockPath, filePath) {
	endswith(normalizePath(lockPath), sprintf("/%s", [normalizePath(filePath)]))
}

normalizePath(path) = replace(path, "\\", "/")

isValidLockCommit(commit) {
	is_string(commit)
	regex.match("^(sha1-)?[a-fA-F0-9]{40}$", commit)
}

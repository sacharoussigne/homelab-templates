{{- define "app.name" -}}{{ .Release.Name }}{{- end -}}
{{- define "app.image" -}}
{{- if or (not .Values.image.repository) (not .Values.image.digest) -}}
{{- fail "image.repository et image.digest sont obligatoires (images par digest uniquement)" -}}
{{- end -}}
{{ .Values.image.repository }}@{{ .Values.image.digest }}
{{- end -}}
{{- define "app.env" -}}
{{- range .Values.env }}
- name: {{ .name }}
  value: {{ .value | quote }}
{{- end }}
{{- range .Values.envFromSecrets }}
- name: {{ .name }}
  valueFrom:
    secretKeyRef: {name: {{ .secret }}, key: {{ .key }}}
{{- end }}
{{- end -}}
{{- define "app.podSecurity" -}}
automountServiceAccountToken: false
securityContext:
  runAsNonRoot: true
  runAsUser: 1000
  seccompProfile: {type: RuntimeDefault}
{{- with .Values.image.pullSecret }}
imagePullSecrets: [{name: {{ . }}}]
{{- end }}
{{- end -}}
{{- define "app.volumeMounts" -}}
- {name: tmp, mountPath: /tmp}
{{- with .Values.databaseCA.configMap }}
- {name: db-ca, mountPath: {{ $.Values.databaseCA.mountPath }}, readOnly: true}
{{- end }}
{{- end -}}
{{- define "app.volumes" -}}
- {name: tmp, emptyDir: {}}
{{- with .Values.databaseCA.configMap }}
- name: db-ca
  configMap:
    name: {{ . }}
    items: [{key: {{ $.Values.databaseCA.key }}, path: ca.crt}]
{{- end }}
{{- end -}}
{{- define "app.containerSecurity" -}}
securityContext:
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  capabilities: {drop: [ALL]}
{{- end -}}

{{- /* Dossiers inscriptibles et fichiers secrets (0.3.0) : application seulement, pas le Job de migrations. */ -}}
{{- define "app.extraVolumeMounts" -}}
{{- range $i, $d := .Values.writableDirs }}
- {name: wd-{{ $i }}, mountPath: {{ $d }}}
{{- end }}
{{- range $i, $f := .Values.secretFiles }}
{{- if $f.writable }}
- {name: sfw-{{ $i }}, mountPath: {{ dir $f.path }}}
{{- else }}
- {name: sf-{{ $i }}, mountPath: {{ $f.path }}, subPath: {{ base $f.path }}, readOnly: true}
{{- end }}
{{- end }}
{{- end -}}
{{- define "app.extraVolumes" -}}
{{- range $i, $d := .Values.writableDirs }}
- {name: wd-{{ $i }}, emptyDir: {}}
{{- end }}
{{- range $i, $f := .Values.secretFiles }}
- name: sf-{{ $i }}
  secret:
    secretName: {{ required "secretFiles[].secret est obligatoire" $f.secret }}
    items: [{key: {{ required "secretFiles[].key est obligatoire" $f.key }}, path: {{ base (required "secretFiles[].path est obligatoire" $f.path) }}}]
{{- if $f.writable }}
- {name: sfw-{{ $i }}, emptyDir: {}}
{{- end }}
{{- end }}
{{- end -}}
{{- /* Copie des fichiers secrets « writable » dans leur dossier inscriptible, avant le démarrage. */ -}}
{{- define "app.initContainers" -}}
{{- range $i, $f := .Values.secretFiles }}
{{- if $f.writable }}
- name: copy-secret-file-{{ $i }}
  image: {{ include "app.image" $ }}
  command: ["cp", "/etc/homelab/secret-files/{{ $i }}/{{ base $f.path }}", {{ $f.path | quote }}]
  resources: {{ toJson $.Values.resources }}
  {{- include "app.containerSecurity" $ | nindent 2 }}
  volumeMounts:
    - {name: sf-{{ $i }}, mountPath: /etc/homelab/secret-files/{{ $i }}, readOnly: true}
    - {name: sfw-{{ $i }}, mountPath: {{ dir $f.path }}}
{{- end }}
{{- end }}
{{- end -}}

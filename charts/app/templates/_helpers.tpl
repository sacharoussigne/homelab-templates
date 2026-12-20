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
